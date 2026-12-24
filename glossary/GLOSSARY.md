# Glossary — the Entity Core Protocol and its extensions

**Version**: 0.1
**Status**: Draft

**First pass, not yet reviewed.** Covers the core protocol (`ENTITY-CORE-PROTOCOL`), the native type system (`ENTITY-NATIVE-TYPE-SYSTEM`), the CBOR encoding (`ENTITY-CBOR-ENCODING`) and the channel documents, and these extensions: EXTENSION-TREE, -INBOX, -CONTINUATION, -SUBSCRIPTION, -CONTENT, -COMPUTE, -REVISION, -REGISTRY, -QUERY, -HISTORY, -TYPE, -NETWORK, -IDENTITY, -SIGNALING, -DISCOVERY, -SUBSTITUTE, -RELAY, -ROLE and -GROUP (with the parts of -QUORUM, -ATTESTATION and -ROUTE that those depend on). Other extensions, the SDK documents, the application conventions and the guides are not yet covered.

This glossary is its own document, and no specification carries a copy of it. The specifications are to cite it rather than define terms themselves; **none of them cites it yet.** **It changes no rule**: each entry points to the section that states the rule, and that section is the authority. Where an entry and its home disagree, the home wins and the entry is wrong.

## How to read an entry

- **Senses are numbered** when the protocol uses a word in more than one meaning, as a dictionary numbers them. Read the sense whose home matches the text in front of you.
- **Home** is the section where the rule lives. **Tier** says which document uses the sense: *core*, *NTS* (native type system), *CBOR* (the encoding), *channel*, or an extension name.
- ***Definition owed*** marks a sense the specification uses without a sentence stating its meaning. The entry then describes how the text uses the word; the home section owes the definition.
- ***Not to be confused with*** gives the meaning a reader from another field would likely assume, where ours differs.
- Words in links have their own entries.

**Index:** [A](#a-section) · [B](#b-section) · [C](#c-section) · [D](#d-section) · [E](#e-section) · [F](#f-section) · [G](#g-section) · [H](#h-section) · [I](#i-section) · [J](#j-section) · [K](#k-section) · [L](#l-section) · [M](#m-section) · [N](#n-section) · [O](#o-section) · [P](#p-section) · [Q](#q-section) · [R](#r-section) · [S](#s-section) · [T](#t-section) · [U](#u-section) · [V](#v-section) · [W](#w-section) · [X](#x-section) · [Z](#z-section)

<a id="a-section"></a>
## A

<a id="abandon"></a>
### abandon

*Also:* system/continuation:abandon, handle_abandon

1. *(EXTENSION-CONTINUATION)* The continuation handler's operation that deletes a suspended continuation at a path, after checking the entity there is of the suspended type; the suspended operation is then lost. — **Home:** CONTINUATION §3.8.
   *Not to be confused with:* Not cancellation of something running: it only deletes a stored suspended entry, which never dispatches afterwards.

2. *(EXTENSION-CONTINUATION)* The default value of a join's `on_incomplete`: when a round's deadline passes with slots missing, the round fails, a `join_incomplete` marker names the missing slots, `received` is reset and the next round opens. — **Home:** CONTINUATION §3.5a.

*See also:* [suspended continuation](#suspended-continuation), [resume](#resume), [completion policy](#completion-policy), [round](#round), [join](#join)

<a id="absent-case"></a>
### absent case

*Also:* absent resource, present-but-empty, effectively empty

*(core)* The behaviour an operation gives when the request carries no `resource` at all. For an operation that does not require a resource, a `resource` that is present but whose effective target list is empty is a different case and must stay distinguishable from a genuinely absent one. — **Home:** core §3.3. ***Definition owed.***
*Not to be confused with:* Not the same as an empty list: an empty effective list after exclusion is 'present but empty', and is refused or answered empty according to the operation's class.

*See also:* [BROAD-RESULT / OPTIONAL-FILTER](#broad-result-optional-filter), [resource](#resource)

<a id="absolute-path"></a>
### absolute path

*Also:* absolute, absolute(grant, frame), peer-relative path

1. *(core)* A path that starts with `/` followed by a peer-id segment, `/{peer_id}/rest`; the leading `/` is the root of the universal tree. A path without the leading `/` is peer-relative and is resolved to the local peer's namespace by canonicalization. — **Home:** core §1.4.
   *Not to be confused with:* Not a POSIX absolute path on one host: the first segment is always a peer-id, and every layer stores and compares this form.

2. *(core)* In the attenuation pseudocode, `absolute(grant, frame)` is a grant with every resource include and exclude canonicalized against a given frame (a peer-id); its other dimensions are returned unchanged. — **Home:** core §5.6.

*See also:* [canonicalize](#canonicalize), [universal address space](#universal-address-space), [frame](#frame)

<a id="absoluteprefix"></a>
### `absolute_prefix`

*Also:* absolute form, peer-qualified prefix, mixed key space

*(EXTENSION-TREE)* The configured prefix resolved to absolute form. A stored path's trie key is that path with `absolute_prefix` trimmed from its front; for the universal tree (`/`) the trim does nothing and keys stay fully qualified. — **Home:** TREE §3.1.

*See also:* [prefix-relative key](#prefix-relative-key), [prefix](#prefix), [universal tree](#universal-tree)

<a id="accept"></a>
### accept

*Also:* at accept, accepting handler, delivery authority

*(EXTENSION-INBOX)* The moment a handler takes on a request that carries `deliver_to`, answering it with an acknowledgement rather than the result. At accept the handler must store the deliver token, every link of its chain and their signatures, because the original request's `included` map ends with that request. — **Home:** INBOX §4.1. ***Definition owed.***
*Not to be confused with:* Not the inbox's own receipt of a delivery (that is `receive`): it is the handler peer taking on the original request.

*See also:* [asynchronous result delivery](#asynchronous-result-delivery), [keep](#keep), [delivery](#delivery)

<a id="acceptedtrustanchors"></a>
### `accepted_trust_anchors`

*Also:* accepted trust anchors

*(EXTENSION-REGISTRY)* The list, on each resolver-chain entry, of trust-anchor variants the receiver will accept from that backend. A binding whose trust anchor is not in the list is not used, and an empty list accepts nothing. — **Home:** REGISTRY §5. ***Definition owed.***
*Not to be confused with:* Not a list of trusted root certificates in the X.509 sense: it filters which kinds of backend answer are acceptable.

*See also:* [trust anchor](#trust-anchor), [backend](#backend), [binding](#binding)

<a id="access-shape"></a>
### access shape

*Also:* public listable index, probe-only namespace, full read access, publish access, default deny, capability matrix

*(EXTENSION-CONTENT)* What a holder can do in one content namespace, decided by which operations its grants cover there: listing alone gives a public listable index, `system/content:get` alone a probe-only namespace (retrieve known hashes, cannot enumerate), both give full read access, `system/content:ingest` gives publish access, neither gives default deny. — **Home:** CONTENT §6.4.3. ***Definition owed.***
*Not to be confused with:* Not an access-control list or role: there is no separate setting; the shape follows from the grants issued.

*See also:* [Hash Tree Presence](#hash-tree-presence), [namespace](#namespace), [namespace-scoped topology](#namespace-scoped-topology), [grant](#grant)

<a id="accessed"></a>
### accessed

*Also:* audit mode, read audit

*(EXTENSION-HISTORY)* A history event type for a read: when a configuration's events list includes "accessed", each read of an entity at a matching path records a transition. Recording reads is called audit mode; it adds a write for every audited read. — **Home:** HISTORY §2.1. ***Definition owed.***

*See also:* [event type](#event-type), [transition](#transition), [history-enabled path](#history-enabled-path)

<a id="acknowledgenamedisclosure"></a>
### `acknowledge_name_disclosure`

*Also:* override acknowledgement, override arm

*(EXTENSION-REGISTRY)* A boolean parameter of `set-resolver-config` by which an operator stores a resolver-config that would otherwise be refused for letting a name-transmitting backend see bare names. It belongs to the call, never to the stored config, and the peer then reports the disclosure at every load. — **Home:** REGISTRY §4.3.
*Not to be confused with:* Not a consent flag stored in the configuration: a stored field could be set by whoever writes the bytes, so the acknowledgement exists only on the operator's capability-gated call.

*See also:* [eligibility](#eligibility), [distribution](#distribution), [operator](#operator)

<a id="acting-on-behalf-of-attestation"></a>
### acting-on-behalf-of attestation

*Also:* acting-on-behalf-of-attestation, system/group/acting-on-behalf-of-attestation, acting_on_behalf_of (message envelope field), attest_acting_on_behalf, revoke_acting_on_behalf, delegate

*(EXTENSION-GROUP)* A record, signed by the group's published handle, that a named member (the delegate) may speak for the group within a scope given as a list of grants, optionally from a start time to an expiry. It stays valid until it expires or is removed by `revoke_acting_on_behalf`, and covers any number of messages within its scope. — **Home:** GROUP §3.5.
*Not to be confused with:* Not a capability: it is checked at the entity level and never walked as a capability chain, and it grants nothing at dispatch. Nor is it an identity-extension attestation kind.

*See also:* [pattern](#pattern), [group](#group), [grant](#grant)

<a id="active-branch"></a>
### active branch

*Also:* active-branch, active

*(EXTENSION-REVISION)* The branch a prefix is currently on, recorded by name in the prefix's revision metadata; commits, merges, cherry-picks and reverts advance that branch's pointer along with the head. It has no value in detached HEAD and cannot be deleted. — **Home:** REVISION §3.1. ***Definition owed.***

*See also:* [branch](#branch), [head](#head), [detached HEAD](#detached-head), [checkout](#checkout)

<a id="active-contenthashformat"></a>
### active `content_hash_format`

*Also:* active format, single active value, active value

*(core)* The one content-hash format selected per connection by the `hash_formats` negotiation: the first match in the initiator's preference order. Everything a peer authors on the wire/identity surface for that connection (envelopes, capabilities it mints for it, signatures) is hashed under it. — **Home:** core §4.5a.
*Not to be confused with:* Not the peer's home format: stored content keeps its own home-format hash and travels self-describing; only the wire/identity surface follows the active format.

*See also:* [home format](#home-format), [system/peer](#system-peer)

<a id="adaptive-index-promotion"></a>
### adaptive index promotion

*Also:* promotion, demotion, promotion threshold, partial retention, write amplification, system/query/index-promoted

*(EXTENSION-QUERY)* An optional, informative pattern: an implementation watches the scans it falls back to for un-indexed fields and automatically promotes heavily queried `(type, field)` pairs to maintained field indexes, and may drop (demote) one that goes unused. — **Home:** QUERY §2.4.1.

*See also:* [field index](#field-index), [secondary index](#secondary-index)

<a id="adaptive-pinging"></a>
### adaptive pinging

*Also:* adaptive suppression, recent activity

*(EXTENSION-NETWORK)* The keepalive loop sends no ping while the connection is in use: an exchange that succeeded within the last interval, including a ping from the other end that this end answered, suppresses the ping and resets the miss count. A loop's own pings do not count as activity for that loop. — **Home:** NETWORK §5.4.

*See also:* [keepalive](#keepalive), [detection bound](#detection-bound)

<a id="additive-no-regression-property"></a>
### additive, no-regression property

*Also:* no-regression, byte-identical to the pre-seam behavior

*(EXTENSION-NETWORK)* The property of the network extension's dispatch seams that, when no extension has registered behind a seam, the seam returns null and dispatch behaves exactly as it did without the seam. — **Home:** NETWORK §10.2.

*See also:* [dispatch-fallback seam](#dispatch-fallback-seam), [live-establishment seam](#live-establishment-seam), [dispatch ladder](#dispatch-ladder)

<a id="address"></a>
### address

*Also:* address primitive

1. *(core)* A value the protocol itself dispatches on or dereferences: an entity's `content_hash` and every `included` key, a hash a protocol algorithm resolves (a capability's `parent`, a signature's `target` and `signer`, a grant's `grantee`/`granter`), a `key_type`, a `peer_id`. A hash held only as a value inside application data is not an address until something resolves it. — **Home:** core §1.2.
   *Not to be confused with:* Not a network or memory address: here it is a hash, a key type or a peer-id that the protocol acts on.

2. *(core)* A published network endpoint for a peer, which also names the channel binding to use (`system/transport.channel`; absent means `ecs`). A dialer speaks only the binding the address names. — **Home:** core §4.0a. ***Definition owed.***

*See also:* [universal address space](#universal-address-space), [audience](#audience), [dispatch chain](#dispatch-chain), [channel binding](#channel-binding), [address space](#address-space), [address gate](#address-gate)

<a id="address-gate"></a>
### address gate

*Also:* address check

*(core)* The step in the dispatch chain that refuses an inbound request naming a foreign namespace, or whose `audience` is not the local peer, with `400 invalid_request`, before verification, handler resolution and permission checks. — **Home:** core §6.5.

*See also:* [audience](#audience), [dispatch chain](#dispatch-chain), [address](#address)

<a id="address-resolution"></a>
### address resolution

*Also:* resolve_profiles

*(EXTENSION-NETWORK)* The step of outbound dispatch that turns a peer name or id into the ordered list of transport profiles to try: an alias if a name was given, then the peer's published profiles sorted by priority and profile id, then static bootstrap configuration. It resolves durable profiles only, never candidates. — **Home:** NETWORK §10.
*Not to be confused with:* Not ARP or DNS: it resolves a peer id to the peer's published transport profiles, not a host name to an IP address.

*See also:* [alias](#alias), [transport profile](#transport-profile), [dispatch ladder](#dispatch-ladder), [candidate](#candidate)

<a id="address-space"></a>
### address space

*Also:* address primitive, content-address space

*(core)* A space of names keyed by format, such as the content-store space keyed by `(content_hash_format, digest)`. The system has four address primitives: content (hash), naming (path), type (name) and identity (peer-id). — **Home:** core §1.2; core §2.6. ***Definition owed.***

*See also:* [universal address space](#universal-address-space), [address](#address), [bridge](#bridge)

<a id="admin-set"></a>
### admin set

*Also:* admin_set, governance-admin-set

*(EXTENSION-GROUP)* The governance pattern in which the group's quorum constituents are the members holding the "admin" role. The set changes as admins are added or removed with `change_role`, and the required number of admin signatures can differ per operation. — **Home:** GROUP §5.2. ***Definition owed.***

*See also:* [governance](#governance), [`change_role`](#changerole), [unified rotation flow](#unified-rotation-flow)

<a id="administrative-invoke"></a>
### administrative invoke

*Also:* administrative advance

*(EXTENSION-CONTINUATION)* An `advance` sent directly to a continuation (not delivered by a trigger), with `reactive_trigger` false. The caller must hold `advance` capability on the continuation path; a caller presenting none is refused with 403. — **Home:** CONTINUATION §3.1b.

*See also:* [reactive trigger](#reactive-trigger), [advance](#advance), [advance authority](#advance-authority)

<a id="admissible"></a>
### admissible

*Also:* admissibility, admissible (transform op), bounded, identity's admissible, identity_admissible, pure, statically analyzable, total

1. *(EXTENSION-ATTESTATION)* A test that a reader of attestations supplies: a successor or a revocation counts toward an attestation's liveness, and a chain walk traverses a link, only if it holds. The default verifies the statement as its attesting party's; a consumer may add requirements but never count an unverified statement. — **Home:** ATTESTATION §4.3.
   *Not to be confused with:* Not a general judgement of acceptability: it names one pluggable predicate passed through every liveness check and chain walk.

2. *(EXTENSION-CONTINUATION)* Of a continuation transform op: meeting the contract every such op must meet, namely total (defined for every input), pure (no clock, randomness, I/O, tree or capability access), bounded (no unbounded iteration) and statically analyzable. Conditionals, loops, regular expressions and arbitrary expressions are not admissible. — **Home:** CONTINUATION §2.2.
   *Not to be confused with:* Not the attestation predicate of the same name; and not a general expression language: anything needing a condition or a loop must be a handler step.

3. *(EXTENSION-IDENTITY)* The identity extension's admissible: a revocation must verify as its attesting party's statement; any other statement must pass identity's structural check and its topology-appropriate signature check. — **Home:** IDENTITY §3.6.

4. *(EXTENSION-CONTINUATION)* The contract every continuation transform op must meet: total (defined for every input), pure (no clock, randomness, I/O, tree or capability access), bounded (no unbounded iteration) and statically analyzable. Conditionals, loops, regular expressions and arbitrary expressions are not admissible. — **Home:** CONTINUATION §2.2.
   *Not to be confused with:* Not a general expression language: anything needing a condition or a loop must be a handler step, not a transform.

*See also:* [live](#live), [chain walk](#chain-walk), [attestation](#attestation), [identity_verify_cert](#identityverifycert), [transform](#transform)

<a id="admission"></a>
### admission

*Also:* admission evidence, admission gate, admission run, admission story, admit, admitted, admitted request, alternate-engine admission

1. *(core)* The point at which an inbound frame on a session becomes an admitted request the peer has taken on. A refusal before that point is a pre-admission refusal and must still be answered with a coded, signed response. — **Home:** core §4.11. ***Definition owed.***
   *Not to be confused with:* Not load-based admission control alone; the core uses the word for a request being taken on at all.

2. *(core)* At a write (`put`): the checks that decide whether an entity may be stored, where a caller exists to receive a refusal. — **Home:** core §6.3. ***Definition owed.***

3. *(core)* In the dispatch chain: validating each path in a request's `resource` (targets and excludes) before handler resolution. — **Home:** core §6.5. ***Definition owed.***

4. *(EXTENSION-COMPUTE)* Accepting an alternate engine as conformant: it is admitted only when the frozen conformance corpus, run in-process with that engine as the evaluator, produces the same materialized boundary as the reference on every vector, with no fallback. — **Home:** COMPUTE §11.3. ***Definition owed.***
   *Not to be confused with:* Not request or connection admission: nothing on the wire is admitted; it is a conformance judgement about an evaluator.

5. *(EXTENSION-DISCOVERY)* In discovery: letting a discovered peer in, which happens only through the user's explicit grant decision on a candidate; a discovery result by itself admits no one. — **Home:** DISCOVERY §4.
   *Not to be confused with:* Not network or session admission: discovery does not connect, and identity is checked afterwards over the admitted channel.

6. *(EXTENSION-REGISTRY)* Of a registry: its own decision, under its issuer policy, whether to issue a requested binding at all. It is the second proof layer, deciding whether this requester may have this name. — **Home:** REGISTRY §6a.9.1.
   *Not to be confused with:* Not the core's admission of a request or a write: this is the registry deciding whether to sign a binding.

7. *(EXTENSION-SIGNALING)* Of the signaling service: what decides whether an offer or collect is accepted. On the wrapped surface it is the signaling-use capability; on the unwrapped surface there is none, and the rate limiter is the whole of it. — **Home:** SIGNALING §8.1. ***Definition owed.***
   *Not to be confused with:* Not access control over who may meet: a shared rendezvous key introduces two peers but never authorizes the session.

8. *(core)* `put` is a receipt path, so the peer validates the submitted entity in two ordered steps, structure then hash, and never computes a `content_hash` on the submitter's behalf. — **Home:** core §6.3.

*See also:* [pre-admission refusal](#pre-admission-refusal), [best-effort coded frame](#best-effort-coded-frame), [dispatch chain](#dispatch-chain), [once](#once), [connection admission](#connection-admission), [alternate engine](#alternate-engine), [materialized-boundary equivalence](#materialized-boundary-equivalence), [deopt](#deopt), [boundary](#boundary), [candidate](#candidate)

<a id="adopt"></a>
### adopt

*Also:* system/type:adopt, system/type/adopt-request

1. *(EXTENSION-TYPE)* The type operation that installs a remote peer's type definition locally: it reads the definition from the remote tree, rewrites its name and any `extends` references to the same peer, flags a name collision, and returns the result for the caller to store; it writes nothing itself. — **Home:** TYPE §7.5.
   *Not to be confused with:* Not a tree copy: the name and references are rewritten, and the handler does not `put` the result.

2. *(EXTENSION-TYPE)* Read a type definition from a remote peer's tree, rewrite its name (and same-peer `extends` references) for local use, and return it; the caller decides whether to store it. — **Home:** TYPE §7.5.
   *Not to be confused with:* Despite the wording, adopt writes nothing: it returns the rewritten definition for the caller to `put`.

*See also:* [type resolution](#type-resolution), [reconcile](#reconcile)

<a id="advance"></a>
### advance

*Also:* advancement, causal advancement, continuation advance

1. *(core)* A continuation taking its next step. Each causal advancement increments the `chain_depth` bound by one; a continuation firing on a fresh external trigger starts again at 0. — **Home:** core §5.9. ***Definition owed.***

2. *(EXTENSION-SUBSTITUTE)* In substitute consultation: moving on to the next source in the chain after an entry yields no usable bytes (not found, a transient error, a hash mismatch or an ingest denial). — **Home:** SUBSTITUTE §3. ***Definition owed.***
   *Not to be confused with:* Not a continuation advancing (the core sense the inbox uses when it delegates to a continuation).

*See also:* [continuation](#continuation), [bounds](#bounds), [chain](#chain), [`cap_denied`](#capdenied)

<a id="advance-authority"></a>
### advance authority

*Also:* advance's caller capability, principal capability of the advance

*(EXTENSION-CONTINUATION)* The authority a continuation's onward dispatch runs under: always the continuation's own stored `dispatch_capability`, never the authority of whoever delivered the trigger. The advance is a new chain root. — **Home:** CONTINUATION §3.6b.
*Not to be confused with:* Not the authority of the delivering peer or its connection: a trigger reaches a continuation, it does not lend it authority.

*See also:* [advance](#advance), [reactive trigger](#reactive-trigger), [administrative invoke](#administrative-invoke), [confused deputy](#confused-deputy), [fresh root](#fresh-root)

<a id="adversary"></a>
### adversary

*Also:* A1, A2, A3, A4, A5, A6, adversaries (A1–A6), adversary A2

1. *(core)* One of the six classes of adversary the core's security properties are stated against: a passive observer, including one recording traffic to decrypt later (A1); an active party on the path (A2); any peer (A3); a relay or store holding signed statements it did not author (A4); a party that learns one session's keys (A5); and skewed, stepped or reset clocks (A6). — **Home:** core §1.12.
   *Not to be confused with:* A2 is the usual on-path or man-in-the-middle attacker.

2. *(core)* An active party between the peers who can read, inject, drop, delay, reorder, replay and redirect bytes, and terminate and open connections. — **Home:** core §1.12.
   *Not to be confused with:* The usual on-path or man-in-the-middle attacker.

*See also:* [channel](#channel)

<a id="advertise"></a>
### advertise

*Also:* system/signaling:advertise, advertise-result, limits, system/signaling/limits

*(EXTENSION-SIGNALING)* The signaling operation that announces a node's endpoint, its size and TTL limits, any lobby constant it overrides, and which of its two listeners it serves, for pool membership. Clients read these limits rather than assuming them. — **Home:** SIGNALING §4.5.
*Not to be confused with:* Not REGISTRY's service advertisement, the deployment-wide signed set of pools, and not the core's advertised grant.

*See also:* [reflection_endpoints](#reflectionendpoints), [bucket](#bucket), [lobby](#lobby)

<a id="advertised-grant"></a>
### advertised grant

*Also:* advertisement discipline

*(core)* A grant a peer offers at connection time, in the initial scope or an operator-configured connection grant set. It must only reference handlers registered on the peer at that time. — **Home:** core §6.2.

*See also:* [grant](#grant)

<a id="advertisedat"></a>
### `advertised_at`

*(EXTENSION-NETWORK)* An optional field of a transport profile: the wall-clock time the peer last asserted the profile. It is advisory only, judged against the consumer's own clock, and must not be used to choose between profiles. — **Home:** NETWORK §6.5.1a. ***Definition owed.***

*See also:* [transport profile](#transport-profile), [priority](#priority)

<a id="advertisement"></a>
### advertisement

*Also:* advertise entity, caps_required, durable advertisement, honest advertisement, limits, presence-backed advertisement, relay advertisement, system/relay/advertise

1. *(EXTENSION-NETWORK)* A peer's published, durable statement of how it can be reached — a transport profile, or a signed transport set — made to third parties. It is distinct from what it leads to: a WebRTC profile advertises that a channel can be negotiated, while the channel itself is session-scoped and never published. — **Home:** NETWORK §6.5.2d. ***Definition owed.***
   *Not to be confused with:* Not a promise that the address answers: a profile in a signed set is the peer's belief about itself. A peer that cannot confirm it is dialable advertises an endpoint-less negotiable profile or an empty set instead.

2. *(EXTENSION-RELAY)* Of a relay: the signed entity it publishes at `system/relay/advertise/{relay_peer_id}` naming the modes it supports, its dial-able endpoints, its limits and the capability needed to use it. A consumer uses it only after verifying it under the relay's key. — **Home:** RELAY §4.1.
   *Not to be confused with:* Not a capability token: "capabilities" here means supported modes and limits. And not a way to find a relay; finding one is the job of a registry or discovery.

3. *(EXTENSION-RELAY)* A signed entity a relay publishes at `system/relay/advertise/{relay_peer_id}` naming the modes it supports, its dial-able endpoints, its limits and the capability needed to use it. A consumer uses it only after verifying it under the relay's key. — **Home:** RELAY §4.1.
   *Not to be confused with:* Not a capability token: "capabilities" here means supported modes and limits. And not a way to find a relay; finding one is the job of a registry or discovery.

*See also:* [transport profile](#transport-profile), [transport set](#transport-set), [dialable](#dialable), [candidate](#candidate), [relay mode](#relay-mode), [retention ceiling](#retention-ceiling)

<a id="advertisement-filtered"></a>
### advertisement-filtered

*Also:* advertisement filter, the filter's matching rule, scope_subset

*(EXTENSION-SIGNALING)* Of an assembled grant: reduced to the entries the granting peer's advertised served scope covers, under the same four-axis subset relation used for attenuation. An entry not covered is dropped whole, not narrowed. — **Home:** SIGNALING §6.5.
*Not to be confused with:* Not exact-operation matching or namespace-prefix matching; both are non-conformant here.

*See also:* [reciprocal grant](#reciprocal-grant), [attenuation](#attenuation), [covers](#covers), [advertised grant](#advertised-grant)

<a id="agent"></a>
### agent

*Also:* agent peer, agent function, agent key, agent cert, P_agent

1. *(EXTENSION-IDENTITY)* The identity function of a peer that acts for the identity toward other peers: it signs the capabilities other peers receive. It is certified by an identity-cert with function agent, issued by the controller in the three-key default or by the identifier in the four-key shape. — **Home:** IDENTITY §4.2.
   *Not to be confused with:* Not an AI or software agent and not a browser user agent: a peer holding the agent function for an identity, typically one per device.

2. *(EXTENSION-IDENTITY)* A peer that serves one identity, with its own peer-config in its own namespace. A host machine can run several agents, one per identity it serves, each a distinct local peer. — **Home:** IDENTITY §3.2. ***Definition owed.***

*See also:* [function](#function), [controller](#controller), [identifier](#identifier), [identity-cert](#identity-cert), [peer-config](#peer-config)

<a id="aggregator"></a>
### aggregator

*Also:* aggregator-as-meta-registry, federation

*(EXTENSION-REGISTRY)* A peer that subscribes to several registry peers' binding subtrees and serves their union as its own binding tree, so a consumer can install it as one backend. It does not re-sign what it collects; receivers verify each binding against its original issuer. — **Home:** REGISTRY §8.2.
*Not to be confused with:* Not a trusted intermediary: an aggregator is transport and adds no authority to the bindings it serves.

*See also:* [backend](#backend), [binding](#binding)

<a id="agility"></a>
### agility

*Also:* hash agility, crypto agility, agility path, agility codec

1. *(core)* The ability of the network to move to a new hash format or key type by allocating a new code, without changing the protocol; wholesale migration is a network adopting a new home format together. — **Home:** core §1.2a. ***Definition owed.***

2. *(channel)* In a channel binding: how the binding changes its cryptography. For `ecs`, by suite name only: a change of KEM, cipher, hash or pattern is a new suite name in the offer. — **Home:** CHANNEL-ECS §2.
   *Not to be confused with:* Not negotiation between bindings: bindings are never negotiated, only named by the address.

*See also:* [home format](#home-format), [allocated](#allocated), [channel binding](#channel-binding)

<a id="algorithm-partition"></a>
### algorithm partition

*(EXTENSION-NETWORK)* In a sharded http-poll content layout, the first shard directory: the two hex characters of the content hash's format code, so each hash algorithm in use gets its own bucket. — **Home:** NETWORK §6.5.3.1.

*See also:* [content_layout](#contentlayout), [format code](#format-code), [http-poll](#http-poll)

<a id="alias"></a>
### alias

*Also:* peer alias, system/peer/alias

1. *(core)* A local, human-readable name for a peer, stored at `system/peer/alias/{name}` and resolved by tree lookup. Alias names are local conventions, not protocol identifiers. — **Home:** core §3.13.
   *Not to be confused with:* Not usable in place of a peer-id in grants: peer IDs are explicit and there is no alias such as "self".

2. *(EXTENSION-TYPE)* Of a type: one of several names under which the same type definition entity is published; all of them resolve to the same node of the type graph. — **Home:** TYPE §1.5.
   *Not to be confused with:* Not a peer alias (`system/peer/alias/{name}`) and not a renaming: the definition is one entity with one content hash.

*See also:* [type graph](#type-graph), [type resolution](#type-resolution)

<a id="all-members"></a>
### all-members

*Also:* all_members, governance-all-members

*(EXTENSION-GROUP)* The governance pattern in which every member's controller's key is a quorum constituent, so membership changes also change the quorum; the threshold can be one for routine acts and higher for protected ones. — **Home:** GROUP §5.3. ***Definition owed.***

*See also:* [governance](#governance), [quorum](#quorum)

<a id="allocated"></a>
### allocated

*Also:* allocated code, Allocated; validation deferred, Validated, Production, Reserved

1. *(core)* A `key_type` or `content_hash_format` code listed in the registry seed table with a status other than Reserved; experimental codes are allocated too. A peer that does not implement an allocated code still refuses it where it must verify it. — **Home:** core §5.2.

2. *(core)* As a registry status, 'Allocated; validation deferred': the algorithm is final but cross-implementation agreement is not yet established. A peer may support it; a key type in this row is addressable, and no peer verifies signatures under it until the core states its exact verification. — **Home:** core §1.2.

*See also:* [key_type](#keytype), [reach requirement](#reach-requirement)

<a id="allowances"></a>
### allowances

*Also:* allowance

*(core)* An optional map in a grant of named privileges that expand access, each interpreted by the handler. Absent means most restricted; delegation may remove a key (narrowing) but may not add one or change a value. — **Home:** core §5.6.

*See also:* [attenuation](#attenuation), [grant](#grant)

<a id="alternate-engine"></a>
### alternate engine

*Also:* alternate execution strategy, engine

*(EXTENSION-COMPUTE)* Any evaluator a peer adds beside the reference evaluator for the same content-addressed IR, such as a faster interpreter, a compiled or fused handler, or a memoizing backend. It is optional and a performance choice; it is conformant only if it meets materialized-boundary equivalence. — **Home:** COMPUTE §11.
*Not to be confused with:* Not a second conformance target: peers are scored against the reference evaluator's boundary, and no peer has to build one.

*See also:* [materialized-boundary equivalence](#materialized-boundary-equivalence), [admission](#admission), [floor](#floor), [deopt](#deopt)

<a id="ambient"></a>
### ambient

*Also:* ambient dispatch, presented credential

*(core)* A locally-originated sub-dispatch that presents no credential: the executing handler's grant decides on all four dimensions. The alternative is a presented credential minted by the target peer, which relaxes only the peers dimension. — **Home:** core §1.4.
*Not to be confused with:* Close to, but narrower than, 'ambient authority' in object-capability writing: here it names one of two arms of the sub-dispatch check.

*See also:* [presented](#presented), [ceiling](#ceiling), [dimension](#dimension)

<a id="anchor"></a>
### anchor

*(EXTENSION-CONTENT)* In a descriptor path, the blob a descriptor describes: the `{B_hex}` segment, the hex of the blob's entity hash, under which all of a publisher's descriptors for that blob are bound. — **Home:** CONTENT §5.3.
*Not to be confused with:* Not a trust anchor: an anchor confers no authority; it only keys where descriptors are found.

*See also:* [leaf](#leaf), [blob](#blob), [trust anchor](#trust-anchor), [semantic anchor](#semantic-anchor)

<a id="announce"></a>
### announce

*Also:* announce-stop, announce session, profile_ref, system/capability/discovery-announce

*(EXTENSION-DISCOVERY)* The discovery operation that advertises the local peer through a backend under a transport profile the backend recognizes. It runs as an announce session until `announce-stop`, a capability revocation or shutdown; stopping a recognized profile that is not running succeeds. — **Home:** DISCOVERY §3. ***Definition owed.***

*See also:* [scan (discovery)](#scan-discovery), [backend](#backend)

<a id="answer"></a>
### answer

*Also:* correlated response, correlated EXECUTE_RESPONSE, miss

*(EXTENSION-NETWORK)* Any response that arrives on the connection correlated to a keepalive ping, whatever its status — a pong, a 429 refusal, or the 501 an end implementing only the core returns. A miss is the absence of an answer within the timeout, or the connection failing. — **Home:** NETWORK §5.0.
*Not to be confused with:* Not only a successful pong: a refusal is an answer, because it shows the other end's dispatch is running.

*See also:* [keepalive](#keepalive), [end](#end), [ping](#ping)

<a id="anti-amplification"></a>
### anti-amplification

*Also:* probe budget

*(EXTENSION-SIGNALING)* A peer sends only a small fixed probe budget of unsolicited traffic to a candidate address and nothing more until that address answers. It is required whether or not the candidate list was signed. — **Home:** SIGNALING §8.3.

*See also:* [candidate](#candidate), [signed-blob](#signed-blob), [punch](#punch)

<a id="anti-downgrade-rule"></a>
### anti-downgrade rule

*Also:* disposition, four dispositions, wire-silence

*(EXTENSION-SIGNALING)* A signed-blob that fails verification is skipped and must never be re-read as its unsigned inner entity. So a reader keeps four outcomes apart: not a signed-blob at all, and the three verification failures. — **Home:** SIGNALING §6.3.

*See also:* [signed-blob](#signed-blob), [bucket](#bucket)

<a id="app-defined-function"></a>
### app-defined function

*Also:* <app-defined>, custom function value, registered app-defined function value

*(EXTENSION-IDENTITY)* A function value other than controller, agent or identifier, carried by an identity-cert for app-specific authority: the app interprets it and identity only ensures the cert chains to the quorum. A value used by a landed extension is recorded, with its registrant, in the identity extension's registered-values table. — **Home:** IDENTITY §4.2.

*See also:* [function](#function), [identity-cert](#identity-cert)

<a id="approve-request"></a>
### approve-request

*Also:* deny-request, operator decision

*(EXTENSION-REGISTRY)* The two operator operations that decide a registration request queued under manual review. Approve issues the binding and records an approved head; deny records a denied head and signs or publishes nothing. — **Home:** REGISTRY §6a.9.3. ***Definition owed.***

*See also:* [decision states](#decision-states), [by-request pointer](#by-request-pointer)

<a id="architecture-supplied-extension"></a>
### architecture-supplied extension

*(core)* One of the extensions published alongside the core (subscription, history, compute, revision, query and others). The core treats them as one set of choices and does not privilege them over a community's own handlers built on the same hooks. — **Home:** core §9. ***Definition owed.***
*Not to be confused with:* Not required: a conformant core peer is a substrate and needs none of them.

*See also:* [extension](#extension), [substrate](#substrate), [conformance profile](#conformance-profile)

<a id="arity-guard"></a>
### arity guard

*Also:* path_required, ambiguous_resource

*(EXTENSION-ROLE)* The check a role operation makes on its resolved target set before acting: no target is refused `400 path_required`, more than one is refused `400 ambiguous_resource`. — **Home:** ROLE §4.4. ***Definition owed.***

*See also:* [absent case](#absent-case), [role handler](#role-handler), [cardinality rule](#cardinality-rule)

<a id="arm"></a>
### arm

*Also:* armed, arming

1. *(core)* To arm (armed): to set, at install time, the standing capability a handler or continuation will later exercise on a principal's behalf, such as a continuation's `dispatch_capability` or an installation grant. — **Home:** core §6.8. ***Definition owed.***
   *Not to be confused with:* Not 'enabled to fire' as with a timer: what is armed is the credential, not the trigger.

2. *(EXTENSION-REGISTRY)* To put a configuration in force by a route outside its defined operations, such as a command-line flag or a direct write. The text makes such arming only a seed for the stored entity, never a second source read at request time. — **Home:** REGISTRY §6a.9.2. ***Definition owed.***
   *Not to be confused with:* Not the core sense of arming a standing capability at install time.

*See also:* [standing capability](#standing-capability), [continuation](#continuation), [seed](#seed)

<a id="arrival"></a>
### arrival

*Also:* cross-peer arrival, arriving

*(EXTENSION-IDENTITY)* A binding of an identity attestation in the local tree that another peer causes, by a sync merge or a remote put alike. The receiving side keeps the statement's entitled signatures, verifies it, and unbinds it if it does not verify (a revocation stays bound). — **Home:** IDENTITY §6.3.
*Not to be confused with:* Not only sync: a remote put is an arrival too.

*See also:* [process_attestation](#processattestation), [entitled signers](#entitled-signers)

<a id="artifact-shape"></a>
### artifact shape

*Also:* owner-cap artifact shape, detached-signature form, tree-as-trust-root form

*(core)* The concrete stored form of the peer-owner capability and seed policy entries: either a signed token with a detached signature, or a tree-root policy entry. Both are floor-conformant; which one a peer uses is implementation-private and is tested only by wire behaviour. — **Home:** core §6.9a.0.

*See also:* [peer-owner capability](#peer-owner-capability), [seed policy](#seed-policy), [policy entry](#policy-entry)

<a id="asof"></a>
### `as_of`

*Also:* the reader's as_of

*(EXTENSION-QUORUM)* The time at which a quorum's signer set, a resolver's answer or an attestation's liveness is evaluated; when unset, the current time. A recovery, retirement or quorum revocation is verified over the quorum's current set at the reader's as_of. — **Home:** QUORUM §4.2. ***Definition owed.***

*See also:* [current signer set](#current-signer-set), [identity-resolved](#identity-resolved), [live](#live)

<a id="assigner-assignee"></a>
### assigner / assignee

*Also:* assigner, assignee, assignees

*(EXTENSION-ROLE)* The assigner is the caller of `system/role:assign`; everything the role would mint must be an attenuation of the assigner's capability. The assignee is the peer named in the assignment path, to whom the role-derived capabilities are granted. — **Home:** ROLE §9.4. ***Definition owed.***

*See also:* [role assignment](#role-assignment), [RL2](#rl2), [grantee](#grantee)

<a id="association-check"></a>
### association check

*Also:* binding.name == norm, name association

*(EXTENSION-REGISTRY)* The resolver's comparison of a binding's own `name` field with the name it was looked up under. A signature proves who issued a binding but not which name it was issued for, so without this check a validly signed binding for one name could answer a query for another. — **Home:** REGISTRY §6a.4.
*Not to be confused with:* Not signature verification: the signature can be valid and the binding still be the answer to a different name.

*See also:* [fourth actor](#fourth-actor), [by-name pointer](#by-name-pointer), [binding](#binding)

<a id="asymmetric-case"></a>
### asymmetric case

1. *(EXTENSION-NETWORK)* Of a session's establishment: the dial-by-address case, in which the handshake produces one grant in one direction. A symmetric rendezvous establishment adds a reciprocal grant; over an asymmetric connection, generic dispatch back toward the dialer fails closed unless a delivery token authorizes it. — **Home:** NETWORK §6.6.

2. *(EXTENSION-NETWORK)* Of NAT: a peer behind NAT and a public peer. It needs no traversal: the NAT'd peer dials out and holds the connection, and the public peer pushes to it down that held socket. — **Home:** NETWORK §6.7.

*See also:* [held](#held)

<a id="async-signature-gathering"></a>
### async signature gathering

*Also:* proposals subtree, draft attestation, complete (attestation)

*(EXTENSION-IDENTITY)* The informative convention for collecting a K-of-N attestation's signatures over time: a draft is published under system/identity/internal/proposals/, each constituent signs it and keeps its signature at its own invariant pointer, and once K valid signatures exist the attestation is complete and can be bound at its canonical path. — **Home:** IDENTITY §8.
*Not to be confused with:* 'proposals' here is a tree subtree of draft attestations, not a specification proposal.

*See also:* [K-of-N node](#k-of-n-node), [invariant pointer](#invariant-pointer), [keep](#keep), [canonical storage path](#canonical-storage-path)

<a id="asynchronous-result-delivery"></a>
### asynchronous result delivery

*(core)* When an EXECUTE carries `deliver_to`, the handler sends its result as a new EXECUTE to the named delivery target instead of returning an EXECUTE_RESPONSE. Peers without inbox delivery ignore the field. — **Home:** core §3.2.

*See also:* [delivery](#delivery)

<a id="attempt"></a>
### attempt

*Also:* next_attempt_at

*(EXTENSION-NETWORK)* In reconnection backoff, the number of retries already fired since the failure began; the drop itself is not a retry. It and the time of the next attempt are computed from failing_since, the backoff configuration and the current time, and are never stored. — **Home:** NETWORK §2.2.1. ***Definition owed.***

*See also:* [backoff](#backoff), [failing_since](#failingsince)

<a id="attenuation"></a>
### attenuation

*Also:* attenuate, delegation that may only narrow, is_attenuated, re-attenuated

1. *(core)* The narrowing of authority from a parent capability to a child: a child may only restrict its parent, never amplify it, on every grant dimension and in its expiry, and each child scope must inherit the excludes of the parent scope covering it. `is_attenuated` checks it on every link of a chain. — **Home:** core §5.6. ***Definition owed.***

2. *(core)* A child capability must be no wider than its parent on every dimension, inherit the excludes of the parent scope covering it, and expire no later than its parent. — **Home:** core §5.6.
   *Not to be confused with:* Not signal attenuation; the object-capability sense of delegating a narrower authority.

*See also:* [delegation](#delegation), [capability](#capability), [chain](#chain), [MIN_DEFINED](#mindefined), [allowances](#allowances)

<a id="attestation"></a>
### attestation

*Also:* system/attestation

1. *(core)* A signed-claim entity, the edge type of the system's signed graph, defined by the attestation extension and consumed by quorum, identity and other extensions. — **Home:** core §1.5a.
   *Not to be confused with:* Not remote/hardware attestation of a platform's state.

2. *(EXTENSION-GROUP)* In the group extension, the group's own signed records — member entries, subgroup entries and acting-on-behalf-of attestations — are also called attestations. Like identity attestations they are checked only at the entity level, never by capability-chain verification. — **Home:** GROUP §3.7. ***Definition owed.***
   *Not to be confused with:* Not hardware or remote attestation (TPM, enclave quotes): a signed statement entity.

*See also:* [quorum](#quorum), [identity](#identity), [signature](#signature), [acting-on-behalf-of attestation](#acting-on-behalf-of-attestation), [member](#member), [subgroup](#subgroup), [cert](#cert)

<a id="attestation-index"></a>
### attestation index

*Also:* impl-private indexes, index reconciliation contract

*(EXTENSION-IDENTITY)* The index that the attestation extension's lookups and walks read, derived from location-index bindings: an attestation is enumerable as live only while it is bound at a path the indexer observes. An unbind, a local create, a sync arrival and a retirement must change it and the location index together. — **Home:** IDENTITY §5.4.
*Not to be confused with:* Not an implementation's private cache: it is bound by a normative contract to agree with the location index.

*See also:* [location index](#location-index), [binding](#binding), [live](#live)

<a id="attesting-attested"></a>
### attesting / attested

*Also:* attesting, attested

*(EXTENSION-ATTESTATION)* The two subject fields of an attestation. The attestation is signed by its attesting party (a peer, or a quorum for a K-of-N claim) and is about its attested entity. For an identity cert, attesting is the issuer (the quorum or a controller) and attested is the key certified; for a handoff, the old and new keys. — **Home:** ATTESTATION §3.1. ***Definition owed.***
*Not to be confused with:* Not remote attestation of hardware or software state (TPM, enclave): an attestation here is any signed claim entity.

*See also:* [attestation](#attestation), [chain walk](#chain-walk), [identity-cert](#identity-cert)

<a id="attribution"></a>
### attribution

*Also:* history attribution

*(core)* Recording which caller and capability a write was made for, for history. The propagated `caller_capability` serves attribution and is never a dispatch gate. — **Home:** core §6.8. ***Definition owed.***
*Not to be confused with:* Not authorization: the recorded capability was not verified through the dispatch chain and is informational.

*See also:* [emit pathway](#emit-pathway)

<a id="audience"></a>
### audience

*Also:* audience tier, tier, storage tier, audience separation, tier separation

1. *(core)* The EXECUTE field naming the peer the request is for. It is required with `author` and is inside the signed entity, so a request taken off its session is valid at no other peer; a peer refuses a request whose `audience` is not itself. — **Home:** core §3.2.
   *Not to be confused with:* Close to the JWT `aud` claim, but it names exactly one peer by peer-id and is checked by the address gate.

2. *(EXTENSION-IDENTITY)* In the identity extension: who a subtree of system/identity/ is exposed to by sync — the identity's own agents (internal), all contacts (public), or one named contact (per-relationship). The tier is decided by path and scopes sync; it does not say which agents hold what. — **Home:** IDENTITY §5.2.
   *Not to be confused with:* Not the core EXECUTE `audience` field (the peer a request is addressed to), and not an access-control list.

*See also:* [author](#author), [expires_at](#expiresat), [carried request](#carried-request), [dual-subtree sync surface](#dual-subtree-sync-surface), [contact](#contact), [canonical storage path](#canonical-storage-path)

<a id="audit-log"></a>
### audit log

*Also:* supersedes chain

*(EXTENSION-REGISTRY)* For bindings, the history recovered by walking each binding's `supersedes` reference back from the current head. It is read by hash lookup when history is needed, not by listing. — **Home:** REGISTRY §6.3.
*Not to be confused with:* Not a separate append-only log file or a resolution log: it is the chain of superseded binding bodies themselves.

*See also:* [head](#head), [binding](#binding), [live](#live)

<a id="auth-class-authz-class"></a>
### auth-class / authz-class

*Also:* AUTHZ_DENY, AUTH_DENY, auth-class, auth/authz discriminator, authorization DENY, authz-class

1. *(core)* The discriminator between the two refusal statuses: auth-class (401) when the request itself cannot be authenticated (no or bad `author` or signature); authz-class (403) when it is authenticated but the signer's capability does not authorize the operation. — **Home:** core §5.2a.

2. *(core)* The test that classes a request-time failure as auth-class (401, the EXECUTE cannot be authenticated) or authz-class (403, it is authenticated but not authorized). — **Home:** core §5.2a.

*See also:* [authentication boundary](#authentication-boundary), [verdict](#verdict)

<a id="authenticate"></a>
### authenticate

*Also:* authenticate operation

*(core)* The connect operation by which the initiator proves its identity after authenticating the responder: an EXECUTE on `system/protocol/connect` with no `author` and no `capability`, carrying its `system/peer` entity, its session proof and the signature. — **Home:** core §4.6.

*See also:* [session proof](#session-proof), [authentication boundary](#authentication-boundary), [auth-class / authz-class](#auth-class-authz-class), [renew](#renew), [authenticated](#authenticated)

<a id="authenticated"></a>
### authenticated

*Also:* of a request

*(core)* Carrying an `author` and a signature that verify, so the request has a verified signer. An authenticated request may still be refused for authorization. — **Home:** core §5.2a. ***Definition owed.***

*See also:* [authenticate](#authenticate)

<a id="authentication-boundary"></a>
### authentication boundary

*(core)* The line between the 401 authentication failures — every connect-time proof-of-possession failure, every request-time authentication failure, and an unresolvable grantee — and the 403 authorization failures, a `DENY` on an authenticated request. At connect time it is the connection handshake. — **Home:** core §4.6; core §8.3.

*See also:* [auth-class / authz-class](#auth-class-authz-class), [authenticate](#authenticate), [session proof](#session-proof), [connection handshake](#connection-handshake)

<a id="author"></a>
### author

*Also:* authored, authored request, authored hash, authors

1. *(core)* Of a request: the identity that signed the EXECUTE, carried in its `author` field as the hash of that identity's `system/peer` entity. A request with an `author` must also carry `capability`, `audience` and a signature. — **Home:** core §4.2a. ***Definition owed.***
   *Not to be confused with:* Not a human content author: it is the signing identity of the request, and it may differ from the peer that sent it (a carried request).

2. *(core)* To author an entity: to construct it and compute its content hash under a chosen format. What a peer authors for a connection's wire/identity surface uses the active format; its own content uses its home format. — **Home:** core §4.5a. ***Definition owed.***

3. *(EXTENSION-HISTORY)* In a history transition: the identity that started the request chain leading to the write — the remote peer for an external request, the local peer for an autonomous operation — carried through handler chains. — **Home:** HISTORY §2.1.
   *Not to be confused with:* Not necessarily the signer of the request that performed the write: it is the initiator of the chain.

*See also:* [audience](#audience), [carried request](#carried-request), [active `content_hash_format`](#active-contenthashformat), [home format](#home-format), [identity](#identity), [authored hash](#authored-hash), [transition](#transition), [autonomous](#autonomous), [execution context](#execution-context)

<a id="authored-hash"></a>
### authored hash

*(core)* The `content_hash` of an identity entity in the form its keyholder presents on the wire. A reference to another peer's identity must use that hash and must not recompute it under the referrer's own format. — **Home:** core §1.8.

*See also:* [author](#author)

<a id="authoritative-data"></a>
### authoritative data

*Also:* authoritative source

*(core)* Entities under the local peer's own namespace. The local peer holds the private key, is the authority for this data, and other peers treat it as the canonical source. — **Home:** core §1.4.

*See also:* [cached remote data](#cached-remote-data), [namespace authority](#namespace-authority), [local view](#local-view)

<a id="authoritative-peer"></a>
### authoritative peer

*Also:* single-authority deployment, authoritative source

*(EXTENSION-REVISION)* Used of a deployment in which one peer is the single authority the others sync from (for a namespace, its owner); syncing from it first keeps the conflicts two unrelated histories join with few. The text does not define it further. — **Home:** REVISION §8.7.3. ***Definition owed.***

*See also:* [caller-perspective](#caller-perspective), [deterministic](#deterministic), [authoritative data](#authoritative-data), [canonical](#canonical)

<a id="authority"></a>
### authority

*Also:* namespace authority, cache authority, authority chain, authority provenance, authority decision, root authority

1. *(core)* The power to act that a capability or grant confers, ultimately derived from the peer-owner capability over the peer's namespace. Which authority a dispatch spends (a handler's grant or the peer's own root authority) is called its authority provenance. — **Home:** core §6.9a; core §1.4. ***Definition owed.***

2. *(EXTENSION-REGISTRY)* In a user-facing name, the part after `@` that names who the user is willing to have resolve it, as in `alice@example.org`. A name carrying one is scoped; a dotted authority looks like a domain, an undotted one like a registry handle. — **Home:** REGISTRY §4.1b. ***Definition owed.***
   *Not to be confused with:* Not the power a capability confers.

*See also:* [capability](#capability), [grant](#grant), [chain](#chain), [peer-owner capability](#peer-owner-capability), [authoritative data](#authoritative-data), [namespace authority](#namespace-authority), [cache authority](#cache-authority), [name](#name), [bare](#bare)

<a id="authority-provenance"></a>
### authority provenance

*Also:* provenance

*(core)* Which authority a dispatch spends — a handler's grant or the peer's own root authority. It, not timing, decides whether the outbound check applies. — **Home:** core §1.4.

<a id="authority-revocation"></a>
### authority revocation

*Also:* authority-revocation rules, authority_revoked

*(EXTENSION-IDENTITY)* A quorum's revocation of an identity cert. It counts only where that quorum is the reader's own anchor for the target and it verifies K-of-N over the quorum's current set; no chain is walked to find the revoker. — **Home:** IDENTITY §4.6.
*Not to be confused with:* Not a capability revocation marker: it removes a cert's function in the identity graph; capabilities others hold end only by marker, expiry or key loss.

*See also:* [revocation](#revocation), [cascade](#cascade)

<a id="authorization-hint"></a>
### authorization hint

*Also:* path hint, compute/lookup/hash path

*(EXTENSION-COMPUTE)* The optional `path` field of a `compute/lookup/hash`: the tree path where the hashed entity is stored. Install reads the entity there, checks its hash and the caller's read access, and seals the hash into the subgraph's authorized set; the path plays no part at evaluation. — **Home:** COMPUTE §2.1.

*See also:* [install audit](#install-audit), [content store access model](#content-store-access-model)

<a id="authorizeddatahashes"></a>
### `authorized_data_hashes`

*Also:* sealed set, authorized data

*(EXTENSION-COMPUTE)* The set of content hashes a subgraph's install validated through authorization hints. During evaluation of that subgraph, a hash reference to a non-compute entity resolves only if its hash is in this set (or the capability carries `content_store_access`); it is not re-checked. — **Home:** COMPUTE §3.3; COMPUTE §4.2.
*Not to be confused with:* 'Sealed' does not mean encrypted or bound to a key: the set is fixed at install time.

*See also:* [authorization hint](#authorization-hint), [content store access model](#content-store-access-model), [subgraph](#subgraph)

<a id="auto-version"></a>
### auto-version

*Also:* auto-versioning, auto_version, revision/auto-version, per-write versioning

*(EXTENSION-REVISION)* A mode, switched on per prefix in its revision config, in which every tree write under the prefix that is not excluded produces one version, chained from the current head, without an explicit commit. — **Home:** REVISION §6.1.
*Not to be confused with:* Not periodic or batched snapshotting: one version per write; and it never pushes to other peers.

*See also:* [revision config](#revision-config), [intermediate version](#intermediate-version), [cascade halt](#cascade-halt), [dedup](#dedup), [exclude](#exclude), [CRDT](#crdt)

<a id="autonomous"></a>
### autonomous

*Also:* autonomous write, autonomous operation, autonomous origination

*(core)* Done by a handler with no external caller, such as a subscription delivery, a timer, background sync or a continuation advancing. The author is the local peer identity, there is no caller capability, and the handler's grant is the sole authority; such an origination is in scope of the sub-dispatch check. — **Home:** core §6.8; core §1.4.
*Not to be confused with:* Not 'the peer acting as itself': an unattended engine spending a handler's grant is still a handler and is checked.

*See also:* [caller](#caller), [authority](#authority)

<a id="awaitstack"></a>
### `await_stack`

*Also:* bounds.await_stack

*(EXTENSION-RELAY)* A field of a request's `bounds`, inside the inner envelope, that detects request/response cycles. A relay cannot read it and never touches it; the relay's own loop bound is `ttl_hops`. — **Home:** RELAY §3.1.1. ***Definition owed.***

*See also:* [ttl_hops](#ttlhops), [inner envelope](#inner-envelope)

<a id="b-section"></a>
## B

<a id="backend"></a>
### backend

*Also:* backend (discovery), backend slot, backend_id, backend_kind, mDNS backend, one-shot backend, registry-assisted discovery, resolver backend

1. *(EXTENSION-DISCOVERY)* A pluggable way of finding peers — mDNS on the local network, the rendezvous backend, later QR codes or a registry — that surfaces candidates into discovery's common grant-prompt flow. A request names it by the `backend` field; an unregistered name is refused. — **Home:** DISCOVERY §1. ***Definition owed.***
   *Not to be confused with:* Not a storage backend, and not a registry name-resolution backend.

2. *(EXTENSION-REGISTRY)* One installed way of answering names, with its own trust model, that the resolver consults through the common resolve operation. Each is named in configuration by its kind (`backend_kind`, e.g. local-name, peer-issued) and identified by `backend_id` (for peer-issued, the registry's peer-id, which is also its trust root). — **Home:** REGISTRY §2. ***Definition owed.***
   *Not to be confused with:* Not a server-side backend or storage backend: it is a name-resolution method inside the resolving peer.

*See also:* [meta-resolver](#meta-resolver), [binding kind](#binding-kind), [resolver-handler contract](#resolver-handler-contract), [local-name](#local-name), [eligibility](#eligibility), [discovery](#discovery), [rendezvous backend](#rendezvous-backend), [candidate](#candidate)

<a id="backoff"></a>
### backoff

*Also:* backoff-config, retry schedule, backoff continuation, on-reconnect-backoff

*(EXTENSION-NETWORK)* The growing delay between a maintained peer's reconnection attempts — exponential by default, or linear or constant, capped at a maximum. The schedule is a pure function of when the failure began, the configuration and the current time, and by default retries forever. — **Home:** NETWORK §2.2.1.
*Not to be confused with:* Not a client backoff that gives up: retrying forever is the default, and a configured bound ends in a terminal reason, not a new status.

*See also:* [attempt](#attempt), [failing_since](#failingsince), [maintain-peer](#maintain-peer), [continuation](#continuation), [backoff continuation](#backoff-continuation)

<a id="backoff-continuation"></a>
### backoff continuation

*(EXTENSION-NETWORK)* The standing continuation maintain-peer installs in the network handler's own namespace to re-dispatch maintain-peer after a failed reconnect; its on_error re-arms it, so a dead peer keeps being retried. — **Home:** NETWORK §4.1.1. ***Definition owed.***

*See also:* [backoff](#backoff)

<a id="bare"></a>
### bare

*Also:* bare value, bare value record, bare hash, bare entity, bare system/hash, bare 2-key form, bare system/hash form

1. *(core)* Bare `*` in a path or resource pattern: peer-relative, so it matches all paths under the local peer only; on a capability it means the granter's own namespace, never every peer. To match all peers, use `/*/*`. — **Home:** core §5.5a; core §1.4.
   *Not to be confused with:* Not a match-everything glob: it is scoped to one namespace.

2. *(core)* Bare `*` in an id-scope pattern (`operations`, `peers`): matches any value. — **Home:** core §3.6.
   *Not to be confused with:* Unlike bare * in a path pattern, this one is unrestricted.

3. *(EXTENSION-COMPUTE)* Of a materialized entity produced by compute: an ordinary entity with no compute kind tags in its data, byte-identical to the same entity built outside compute; an entity-valued field holds a plain `system/hash` reference. — **Home:** COMPUTE §2.3.
   *Not to be confused with:* Not the core's bare `*` pattern: here bare means free of compute's internal kind tags.

4. *(EXTENSION-REGISTRY)* Of a user-facing name: carrying no `@authority`, no `scheme:` prefix and no recognised typed suffix, so the user named no one to ask. A bare name must never reach a backend that would send it to a third party. — **Home:** REGISTRY §4.1b.

5. *(EXTENSION-RELAY)* Of a content hash written `<system/hash>` in RELAY schemas: the hash in its bare 2-key form, the ECF encoding of `{type: "system/hash", data: <H>}`. — **Home:** RELAY §3.0.

6. *(EXTENSION-RELAY)* Of `envelope_inner`: the raw content-hash bytes (format byte followed by the digest), carried as a byte string with no wrapping. — **Home:** RELAY §3.1. ***Definition owed.***
   *Not to be confused with:* Not the 2-key form of sense 1: here "bare" means unwrapped bytes.

*See also:* [canonicalize](#canonicalize), [pattern](#pattern), [field-spec](#field-spec), [entity](#entity), [bare value](#bare-value), [bare hash](#bare-hash), [materialized](#materialized), [in-flight representation](#in-flight-representation), [kind](#kind), [authority](#authority)

<a id="bare-hash"></a>
### bare hash

*Also:* BARE

1. *(core)* A hash supplied by a caller as signing input. The core never signs one; it signs only what it constructed or a domain-tagged input. — **Home:** core §7.3. ***Definition owed.***

2. *(EXTENSION-DISCOVERY)* In discovery's entity fields: a reference to another entity written as its `system/hash` directly in a field, not through a `refs:` block. — **Home:** DISCOVERY §2.1. ***Definition owed.***
   *Not to be confused with:* Not the core sense (a caller-supplied hash given as signing input), and not SUBSTITUTE's bare-hash query.

*See also:* [bare](#bare), [bare-hash query](#bare-hash-query)

<a id="bare-value"></a>
### bare value

*(NTS)* A field value stored directly (a primitive, or a flat record of a named type's fields) with no `{type, data}` envelope; the type is implied by the field-spec. — **Home:** NTS §2.8.

*See also:* [bare](#bare)

<a id="bare-hash-query"></a>
### bare-hash query

*(EXTENSION-SUBSTITUTE)* A content request for a hash with no claimed source peer. It never triggers substitute consultation; the answer is the ordinary miss. — **Home:** SUBSTITUTE §4.
*Not to be confused with:* Not the HTTP convention's bare-hash fetch (Mechanism A), which fetches by hash from a source whose claimed peer is known.

*See also:* [claimed source](#claimed-source), [chain](#chain)

<a id="base-permission"></a>
### base permission

*Also:* map_operation, tree_handler_path_permission

*(EXTENSION-TREE)* One of the two permissions, `get` and `put`, that the tree handler maps each tree operation to before the path-level check. `snapshot` and `extract` map to `get`, `merge` to `put`; `diff`, `create` and `destroy` map to none and get no path-level check. — **Home:** TREE §11.

*See also:* [two-level authorization](#two-level-authorization), [no path subject](#no-path-subject)

<a id="base58"></a>
### Base58

*Also:* Base58 (Bitcoin alphabet), peer_id_base58

*(core)* The text encoding used for peer-ids, with the Bitcoin alphabet given in the constants section. — **Home:** core §8.5. ***Definition owed.***
*Not to be confused with:* Other Base58 alphabets exist (e.g. Flickr's); only the Bitcoin alphabet is used.

<a id="bearer-credential"></a>
### bearer credential

*Also:* bearer secret, bearer token

1. *(core)* A credential that grants authority to whoever holds it. The core states that no core value is a bearer secret: a delivered token is bound to its grantee, so losing confidentiality never loses authority. — **Home:** core §4.0. ***Definition owed.***
   *Not to be confused with:* Not an OAuth bearer token: possession alone is never enough, because the grantee must be the request's author.

2. *(core)* A token made to be presented by its grantee in a request, as opposed to a peer's stored authority, which is never presented. In this sense the core says a grant minted at a caller's request is *"never a bearer credential"*, and that every handshake and `renew` *"mints a bearer token"* from a policy entry. Such a token still works only for its grantee. — **Home:** core §6.2; core §5.2. ***Definition owed.***
   *Not to be confused with:* Not sense 1: a token in this sense is useless without its grantee's key. The two senses are opposite, and sense 1 is the one the core says no core value has.

*See also:* [grantee](#grantee), [capability](#capability), [channel](#channel), [stored authority](#stored-authority), [minted_under](#mintedunder)

<a id="behavioral-presence"></a>
### behavioral presence

*(core)* The requirement that a core hook (register, dispatch, emit, capability, connect) actually performs its specified behaviour when invoked, not merely that its types are published. A `501` on `register` or `unregister` from a peer claiming the core profile is non-conformant. — **Home:** core §6.13.

*See also:* [conformance profile](#conformance-profile), [substrate](#substrate)

<a id="best-effort-coded-frame"></a>
### best-effort coded frame

*(core)* The coded refusal a peer sends for a frame it could not decode far enough to name: it carries no `request`, and after a desynchronizing refusal it alone discharges the peer's obligation before the forced close. — **Home:** core §4.11.

*See also:* [pre-admission refusal](#pre-admission-refusal), [admission](#admission), [request](#request)

<a id="best-effort-rule"></a>
### best-effort rule

*Also:* best-effort structural navigation

*(EXTENSION-CONTINUATION)* The rule that continuation transforms never fail: if decoding the result fails or a navigation finds a missing path, the original unmodified result is passed on, and an op given a missing or ill-typed field is a no-op. — **Home:** CONTINUATION §2.2.

*See also:* [transform](#transform), [admissible](#admissible)

<a id="best-effort-rule-transforms"></a>
### best-effort rule (transforms)

*(EXTENSION-CONTINUATION)* When decoding the result fails or a path is missing, the original result (or a null value) is passed on unchanged, and an op that cannot apply is a no-op. — **Home:** CONTINUATION §2.2.
*Not to be confused with:* Not 'best-effort delivery': this is about transform evaluation, not message delivery.

*See also:* [best-effort rule (transforms)](#best-effort-rule-transforms)

<a id="binding"></a>
### binding

*Also:* bind, bound, unbound, channel binding, binding value, binding layer, scope binding, let binding

1. *(core)* The association of a tree path with a content hash in the location index. `put` stores the entity and binds the path to its hash; a path may be bound and also be a prefix for child paths. — **Home:** core §1.7; core §6.3.
   *Not to be confused with:* Not variable or socket binding.

2. *(EXTENSION-COMPUTE)* In a `compute/let`: a pair of a name and the hash of an expression whose value is bound to that name for the body; bindings are evaluated in order, each seeing the earlier ones. — **Home:** COMPUTE §2.1 (compute/let).
   *Not to be confused with:* Not a tree binding (path to hash): this is a name in an evaluation scope.

3. *(EXTENSION-COMPUTE)* In an evaluation scope or a captured `compute/scope`: a name mapped to an evaluated value, tagged as either an inline value or a hash reference to an entity. — **Home:** COMPUTE §2.3 (compute/scope).

4. *(EXTENSION-TREE)* The association of a path with a content hash in a tree. A tree's bindings are its data, a flat mutable map; a path may be bound and also be the prefix of other bound paths. — **Home:** TREE §2.1.
   *Not to be confused with:* Not a file-or-directory entry: a bound path can also have children.

5. *(core)* Checking at the receive boundary that each `included` map key is the content hash of the entity under it. — **Home:** core §1.8.

*See also:* [tree](#tree), [location index](#location-index), [channel](#channel), [C-0 … C-5](#c-0-c-5), [session proof](#session-proof), [included](#included), [emit pathway](#emit-pathway), [channel binding](#channel-binding), [binding value](#binding-value), [binding layer](#binding-layer)

<a id="binding-kind"></a>
### binding kind

*Also:* binding.kind, kind, self-certifying, local-name, peer-issued, dns-txt, well-known-url, did-web

*(EXTENSION-REGISTRY)* The field of a name binding saying which mechanism produced it and how it is verified: self-certifying, local-name, peer-issued, dns-txt, well-known-url, did-web, out-of-band or consensus-anchored. The same names (hyphenated) are the `backend_kind` values, and each maps to one trust-anchor variant; an unknown kind is ignored with a warning. — **Home:** REGISTRY §2.4.1; REGISTRY §3. ***Definition owed.***
*Not to be confused with:* Not the core or ATTESTATION `properties.kind`.

*See also:* [backend](#backend), [trust anchor](#trust-anchor), [binding](#binding)

<a id="binding-layer"></a>
### binding layer

*(core)* A language binding of an SDK that a shipped peer may use to satisfy a core MUST. — **Home:** core §6.9a.3. ***Definition owed.***

*See also:* [binding](#binding)

<a id="binding-value"></a>
### binding value

*(core)* A byte string both ends of a channel compute, to which each contributed fresh randomness (C-0), and which every session proof signs so it is valid for no other connection. — **Home:** core §4.0.
*Not to be confused with:* This is the sense closest to the security literature's 'channel binding'.

*See also:* [binding](#binding)

<a id="binding-manifest"></a>
### binding-manifest

*Also:* signed manifest, coverage, delegated manifest, sharded manifest

*(EXTENSION-REGISTRY)* An optional signed entity listing a registry's whole name-to-hash index, for fetching it in one round trip. When present it must verify, and its `coverage` says whether a name it omits is absent (`complete`) or must be looked up per name (`partial`). — **Home:** REGISTRY §6a.7.

*See also:* [by-name pointer](#by-name-pointer), [enumeration](#enumeration), [binding](#binding)

<a id="blob"></a>
### blob

*Also:* system/content/blob, content blob, blob manifest, message

1. *(EXTENSION-CONTENT)* The `system/content/blob` entity that stands for a piece of binary content: it lists, in order, the hashes of the chunk entities holding the bytes, with the total size and the chunking configuration. It holds no bytes and no metadata; identical content chunked the same way gives the same blob hash. — **Home:** CONTENT §2.1.
   *Not to be confused with:* Not a database BLOB or an opaque byte string: the bytes are in the chunks, and the blob is only their ordered list.

2. *(EXTENSION-SIGNALING)* To the signaling service: an opaque byte string deposited at a key, which it stores and returns without decoding. — **Home:** SIGNALING §4.3.
   *Not to be confused with:* Not a git blob object or a database BLOB column.

3. *(EXTENSION-SIGNALING)* To the peers: the canonical entity wire encoding of a coordination entity, data embedded verbatim; what a bucket actually holds is a signed-blob envelope. — **Home:** SIGNALING §6.2.

*See also:* [chunk](#chunk), [chunking configuration](#chunking-configuration), [manifest](#manifest), [content pattern](#content-pattern), [no-metadata invariant](#no-metadata-invariant), [content store](#content-store), [bucket](#bucket), [signed-blob](#signed-blob), [coordination message](#coordination-message), [deposit](#deposit)

<a id="bootstrap"></a>
### bootstrap

*Also:* bootstrap handler, bootstrap type, built-in, bootstrapped, Bootstrap grant convention, bootstrap-policy, Bootstrap logic

1. *(core)* The out-of-band, implementation-defined step by which initial authority (such as the configure capability) reaches the operator, and the peer-owner capability established at initialization. — **Home:** core §6.2; core §6.9a. ***Definition owed.***

2. *(EXTENSION-ROLE)* In the role extension, an older name still used in places for the initial grant convention and its policy; the identity extension uses the same word for what this extension calls startup-time. — **Home:** ROLE §7. ***Definition owed.***

3. *(EXTENSION-SUBSCRIPTION)* In the mirror recipe: the first write to a fresh mirror path. A created event has no previous hash, so the recipe passes the zero hash as expected_hash and the put succeeds only if the path is still unbound. — **Home:** SUBSCRIPTION §2.2.
   *Not to be confused with:* Not initial authority reaching a peer (the core sense): here it is only the create-only first write of a mirror.

*See also:* [handler](#handler), [peer-owner capability](#peer-owner-capability), [bootstrap handlers](#bootstrap-handlers), [bootstrap types](#bootstrap-types), [initial grant policy](#initial-grant-policy), [startup-time derivation](#startup-time-derivation), [mirror recipe](#mirror-recipe), [zero hash](#zero-hash), [CAS](#cas)

<a id="bootstrap-exemption"></a>
### bootstrap exemption

*Also:* bootstrap

*(EXTENSION-GROUP)* The one exception to the rule that group operations arrive as dispatched EXECUTEs: the first `form` on a new group runs with the hosting peer owner's own authority (L0) instead. Its correctness is judged by the records it leaves, not by the messages exchanged. — **Home:** GROUP §6.2.

*See also:* [form](#form), [L0 / L1](#l0-l1), [bootstrap](#bootstrap), [post-state conformance](#post-state-conformance)

<a id="bootstrap-handlers"></a>
### bootstrap handlers

*(core)* The handlers that exist from system initialization, before any handler can be registered, with their manifests, types and grants installed then. Tree, handlers and connect MUST exist; the types handler SHOULD. — **Home:** core §6.9.
*Not to be confused with:* Not a boot loader.

*See also:* [bootstrap](#bootstrap)

<a id="bootstrap-types"></a>
### bootstrap types

*(NTS)* The 14 seed types needed to define every other type. Implementations recognize them without resolving them from the tree. — **Home:** NTS §1.3.
*Not to be confused with:* Not a compiler self-hosting stage, although `system/type` does define itself.

*See also:* [bootstrap](#bootstrap)

<a id="bootstrap-with-precedes"></a>
### bootstrap-with-precedes

*Also:* precedes, precede, bootstrap-with-precedes pattern

*(EXTENSION-REGISTRY)* The pattern in which a distribution ships a build with a preconfigured resolver-config, pinned registry peer-ids and pre-cached signed bindings ("precedes"), so a new user inherits that trust by accepting the build and may change any of it. A precede is only a warm cache: it is verified exactly like a fetched binding. — **Home:** REGISTRY §7.1.
*Not to be confused with:* Not the core's bootstrap (how initial authority first reaches a peer): here it means shipped defaults the user can override.

*See also:* [distribution](#distribution), [binding](#binding), [backend](#backend)

<a id="bound"></a>
### bound

*Also:* bound hash, bound content hash, unbound, connection binding

1. *(EXTENSION-NETWORK)* Of a hash: the content hash a tree path currently resolves to. The http-poll leaf route returns it as a system/hash pointer, and the consumer fetches the entity with a second request. — **Home:** NETWORK §6.5.3.1.

2. *(EXTENSION-NETWORK)* Of a peer: having a connection the dispatch layer currently holds for it. Eviction unbinds a peer; being unbound is not being demoted, and a peer can be unbound while its status is still connected. — **Home:** NETWORK §5.4a. ***Definition owed.***

*See also:* [binding](#binding), [eviction](#eviction), [connected / suspect / disconnected](#connected-suspect-disconnected)

<a id="boundary"></a>
### boundary

*Also:* receive boundary, boundary conformance, validation boundary, materialized boundary, boundary set, dispatch boundary, demand boundary

*(core)* The point where bytes pass between peers. The conformance contract is there: what a peer emits and accepts, never its internal architecture. — **Home:** core §1.11.

*See also:* [bridge](#bridge), [pre-admission refusal](#pre-admission-refusal), [admission](#admission), [authentication boundary](#authentication-boundary), [receive boundary](#receive-boundary), [validation boundary](#validation-boundary), [materialized-boundary equivalence](#materialized-boundary-equivalence), [materialized](#materialized), [in-flight representation](#in-flight-representation), [error-as-value](#error-as-value)

<a id="bounded-fan-out"></a>
### bounded fan-out

*Also:* subscription capacity, at capacity, max_subscribers_per_prefix, current_subscriber_prefixes

*(EXTENSION-SUBSCRIPTION)* A peer's limit on how many direct subscribers it accepts per watched prefix (max_subscribers_per_prefix, optionally advertised at system/config/subscription). A subscribe beyond the limit is answered with a redirect to peers already receiving the prefix rather than accepted. — **Home:** SUBSCRIPTION §2.7, §3.1.
*Not to be confused with:* Not a queue or rate limit: the extra subscriber is pointed at other peers, not delayed or dropped.

*See also:* [redirect](#redirect), [dissemination tree](#dissemination-tree), [K](#k)

<a id="bounded-third-party-load-per-peer"></a>
### bounded third-party load per peer

*(EXTENSION-NETWORK)* The invariant behind the live-establishment seam's last three obligations: the traffic that reaching one peer puts on shared third-party infrastructure (signaling carriers, reflectors) stays bounded — one retry authority, one establishment in flight, and a bounded rate of consultations. — **Home:** NETWORK §10.3.

*See also:* [live-establishment seam](#live-establishment-seam), [consultation frequency bound](#consultation-frequency-bound), [carrier](#carrier)

<a id="bounds"></a>
### bounds

*Also:* system/bounds, ttl, bounds error codes

*(core)* Limits that travel with an operation through the system (`ttl`, `budget`, `chain_depth`, `cascade_depth`, plus `chain_id`, `visited`). If an EXECUTE carries none, the receiving peer applies its own defaults. — **Home:** core §5.9; core §3.11.

*See also:* [budget](#budget), [cascade](#cascade)

<a id="bounds-ttl"></a>
### `bounds.ttl`

*(core)* A request's resource backstop, a count decremented once per dispatch, including internal sub-dispatches; at zero the request fails `ttl_exhausted`. — **Home:** core §5.9.
*Not to be confused with:* Not a time: this ttl is a count of dispatches, as in an IP hop limit.

*See also:* [ttl](#ttl)

<a id="branch"></a>
### branch

*Also:* branches, branch pointer, branch (operation)

1. *(EXTENSION-REVISION)* A named pointer to a version, stored by name in the prefix's revision metadata; it advances when a version is made while it is the active branch. The branch operation creates, lists and deletes them. — **Home:** REVISION §3.1.
   *Not to be confused with:* Not a copy of the data, only a hash pointer; unlike a tag, it moves.

2. *(EXTENSION-REVISION)* A line of development in the version DAG: the versions on one side of a divergence, which a merge version reconciles. — **Home:** REVISION §2.1. ***Definition owed.***

*See also:* [active branch](#active-branch), [head](#head), [tag](#tag), [checkout](#checkout), [detached HEAD](#detached-head)

<a id="bridge"></a>
### bridge

*Also:* translation bridge, bridge-translator handler

1. *(core)* An implementation's own translation between its internal representation and the conformant boundary form. An implementation may diverge internally as long as it owns this bridge. — **Home:** core §1.11.

2. *(core)* At the edge between content-address spaces: a handler that understands two hash formats and translates content between them. Cross-format convergence this way is experimental and out of the core's scope. — **Home:** core §1.5. ***Definition owed.***
   *Not to be confused with:* Not a network bridge.

*See also:* [boundary](#boundary), [home format](#home-format), [snapshot](#snapshot), [external-system bridge](#external-system-bridge)

<a id="broad-pattern"></a>
### broad pattern

*Also:* broad, narrow, narrow pattern, classifier

*(EXTENSION-REGISTRY)* A name-matching pattern that can match at least one bare name. A pattern is narrow only if it has no `*`, contains a literal `@`, has a literal head ending in `:`, or ends in a listed typed suffix; everything else is broad. — **Home:** REGISTRY §4.1b.

*See also:* [bare](#bare), [eligibility](#eligibility), [catch-all](#catch-all), [name matcher](#name-matcher)

<a id="broad-result-optional-filter"></a>
### BROAD-RESULT / OPTIONAL-FILTER

*Also:* BROAD-RESULT, OPTIONAL-FILTER

*(core)* The two classes of operation that do not require a resource. For BROAD-RESULT the absent case ranges over more than the caller named (e.g. `get` of the root listing), so a present-but-empty resource is refused `400 path_required`; for OPTIONAL-FILTER the resource narrows a result, so an empty filter answers an empty result. An operation that declares neither is BROAD-RESULT. — **Home:** core §3.3.

*See also:* [absent case](#absent-case)

<a id="browser-peer"></a>
### browser peer

*Also:* ephemeral-keypair browser peer, initiation asymmetry

*(EXTENSION-NETWORK)* A peer running in a web browser. It cannot accept inbound connections, so it always initiates them and is responsible for its own reconnection; with an ephemeral keypair it gets a new peer id, and so no session, on every reload. — **Home:** NETWORK §14.

*See also:* [listener](#listener), [held](#held), [initiator / responder](#initiator-responder)

<a id="bucket"></a>
### bucket

*Also:* bucket semantics, bucket-read filters, TTL-reaped, refuse, don't evict, bucket-sort invariant, bucketSize

1. *(EXTENSION-SIGNALING)* The set of blobs the signaling service holds at one rendezvous key: appended to by offer, deduplicated by content hash, read oldest first by a non-destructive collect, removed only by TTL. A full bucket or an over-size blob is refused, never evicted or truncated. — **Home:** SIGNALING §5.
   *Not to be confused with:* Not a storage bucket of durable objects, and not a token bucket: it is short-lived and holds a few kilobytes.

2. *(EXTENSION-TREE)* A trie-node entry holding up to three `[key, value_hash]` tuples, sorted by key; when a fourth key routes to it, it is replaced by a link to a sub-node. — **Home:** TREE §3.1.

3. *(EXTENSION-TREE)* In the trie parameters, one of the K = 32 positions of a node selected by five hash bits. — **Home:** TREE §3.1. ***Definition owed.***

*See also:* [blob](#blob), [collect](#collect), [offer](#offer), [deposit](#deposit), [rendezvous](#rendezvous), [trie](#trie), [link](#link)

<a id="budget"></a>
### budget

*Also:* budget_consumed, max_budget, operations, compute budget, budget_exhausted

1. *(core)* A bound carried with an operation: the work units remaining, decremented by handler processing and passed on as what is left. — **Home:** core §5.9. ***Definition owed.***

2. *(EXTENSION-COMPUTE)* The evaluator's two counters for one evaluation: `operations`, decremented once per `evaluate()` step and never restored, and `depth`, decremented on each nested evaluation and restored on return. Their limits come from the request, the bounds and the capability's `system/compute` constraint, whichever is smallest. — **Home:** COMPUTE §5.1; COMPUTE §5.2.
   *Not to be confused with:* Not a time or money budget: it counts logical evaluation steps.

3. *(core)* An optional EXECUTE_RESPONSE field reporting how many operations the request's processing consumed, for cross-peer accounting between trusting peers. Absent means each peer enforces its own budget. — **Home:** core §3.3.
   *Not to be confused with:* A trust signal, not an authorization signal.

*See also:* [bounds](#bounds), [ttl](#ttl), [evaluate() step](#evaluate-step), [depth](#depth), [evaluation-limit codes](#evaluation-limit-codes), [constraint](#constraint)

<a id="builtin"></a>
### builtin

*Also:* builtin handler, builtin path, system/compute/builtins/*, collection builtins, args types, canonical/logical operation name, override prohibition

*(EXTENSION-COMPUTE)* A standard-library operation at `system/compute/builtins/*` (arithmetic, compare, logic, field, construct, the collection operations such as map, filter and fold, and store). Builtins are evaluated inside the evaluator and dispatch no EXECUTE, and must not be overridden by a registration. — **Home:** COMPUTE §3.5. ***Definition owed.***
*Not to be confused with:* Not a host-language builtin: it is a named path whose meaning every peer must share, which is why overriding it is refused.

*See also:* [compute/apply](#compute-apply), [consumed position](#consumed-position), [contained position](#contained-position), [handler mode](#handler-mode)

<a id="bulk-attestation-sync"></a>
### bulk attestation sync

*Also:* bulk sync, bulk-sync flow

*(EXTENSION-GROUP)* A federation convenience in which a parent group copies its opted-in members' agent certificates into a partnership group's reach, instead of each member publishing them individually. The partnership then trusts the parent's copying flow. — **Home:** GROUP §7.4.

*See also:* [per-member individual sharing](#per-member-individual-sharing), [federation](#federation), [cert](#cert)

<a id="by-name-pointer"></a>
### by-name pointer

*Also:* by-name index, system/registry/binding/by-name/

*(EXTENSION-REGISTRY)* The tree pointer a registry keeps at `system/registry/binding/by-name/{name}` holding the hash of the current binding for that name: its live name-to-hash index. Because whoever serves the bytes chooses what the pointer says, a resolver must still check the binding's own name. — **Home:** REGISTRY §6a.3.

*See also:* [association check](#association-check), [binding](#binding), [head](#head), [fourth actor](#fourth-actor)

<a id="by-request-pointer"></a>
### by-request pointer

*Also:* system/registry/pending/by-request/

*(EXTENSION-REGISTRY)* The pointer at `system/registry/pending/by-request/{target_peer_id}/{name}` holding the hash of the current pending registration for that pair, which a requester polls when it no longer holds the original reply. There is at most one such head per pair. — **Home:** REGISTRY §6a.9.3.

*See also:* [decision states](#decision-states), [approve-request](#approve-request), [head](#head)

<a id="by-target-revocation-index"></a>
### by-target revocation index

*Also:* revocation index, by-target

*(EXTENSION-REGISTRY)* A registry's keyed index at `system/registry/revocation/by-target/{hex(binding_hash)}` from a binding's hash to its revocation. It is a performance structure only: a present entry that verifies proves revocation, a missing one proves nothing. — **Home:** REGISTRY §6a.6.
*Not to be confused with:* Not a revocation list a resolver can treat as complete.

*See also:* [revocation](#revocation), [fourth actor](#fourth-actor), [ttl](#ttl)

<a id="byte-exact"></a>
### byte-exact

*(EXTENSION-SIGNALING)* Of a tag or secret string: used as the exact bytes given, with no Unicode normalization and no case-folding, so both peers derive the same key. Charset policy is left to the application. — **Home:** SIGNALING §3.3.
*Not to be confused with:* Not case-insensitive or normalized matching as many string libraries do by default.

*See also:* [tag](#tag), [secret](#secret), [rendezvous](#rendezvous), [silent never-meet](#silent-never-meet)

<a id="byte-identical-output"></a>
### byte-identical output

*Also:* byte-identical-output fuzzer, cross-impl fuzzer

*(EXTENSION-TREE)* The cross-implementation invariant for tries: the same binding set under the pinned parameters yields the same bytes for every trie node, whatever algorithm or insert/delete history built it. A fuzzer comparing root hashes across implementations over random insert/delete sequences is a conformance MUST. — **Home:** TREE §3.3.

*See also:* [trie](#trie), [canonical](#canonical)

<a id="c-section"></a>
## C

<a id="c-0-c-5"></a>
### C-0 … C-5

*Also:* channel properties, C-0, C-1, C-2, C-3, C-4, C-5, channel contract

*(core)* The properties a channel binding provides for the frame stream in each direction. Every binding provides C-0 (a fresh binding value) and C-5 (whole transport messages, in order); a secure binding also provides C-1 confidentiality and integrity, C-2 order and no replay, C-3 an exclusive binding value derived from the key exchange, and C-4 a protected negotiation. — **Home:** core §4.0.

*See also:* [channel](#channel), [binding](#binding), [secure binding](#secure-binding), [adversary](#adversary)

<a id="cache-authority"></a>
### cache authority

*(core)* A peer's control over its own local view of another peer's subtree. It does not make that data true; the other peer's key stays the namespace authority. — **Home:** core §1.4.

*See also:* [authority](#authority)

<a id="cached-remote-data"></a>
### cached remote data

*(core)* Entities under other peers' namespaces held in the local tree: the local peer's knowledge of them, which it controls but which is not authoritative. — **Home:** core §1.4.
*Not to be confused with:* Not a transparent cache that is invalidated automatically: it is ordinary local data under another peer's namespace.

*See also:* [authoritative data](#authoritative-data), [cache authority](#cache-authority), [local view](#local-view)

<a id="caller"></a>
### caller

*Also:* live caller, caller_capability, caller capability, principal

1. *(core)* The party whose request a handler is serving. In a chain of sub-requests the original external caller's identity propagates as the author; an autonomous operation has no caller. — **Home:** core §6.8. ***Definition owed.***

2. *(core)* The original external caller's capability, propagated unchanged through a chain of sub-requests. It is used for the caller-specified-path check and for history attribution, and is never a dispatch gate. — **Home:** core §6.8. ***Definition owed.***
   *Not to be confused with:* Not the authority for a sub-dispatch: that is always the executing handler's grant. Not the [presented](#presented) capability, which is the one a request carries; the two coincide only at a first-hop dispatch.

3. *(EXTENSION-ROLE)* In the role extension: the capability presented by the caller of `:assign`, `:define`, `:unassign` or `:delegate`. Everything the operation would mint must be an attenuation of it; its expiry also bounds the minted token's lifetime. — **Home:** ROLE §5.3. ***Definition owed.***
   *Not to be confused with:* Not a parent link of the minted capability: role-derived capabilities are roots.

*See also:* [author](#author), [attribution](#attribution), [autonomous](#autonomous)

<a id="caller-exclude"></a>
### caller exclude

*(core)* The optional `exclude` of a request's `resource` — paths or patterns the request skips within its targets. For a pattern target, the caller must exclude every path the grant excludes that overlaps it, or the request fails; an unmatchable caller exclude covers every target. — **Home:** core §3.2. ***Definition owed.***

*See also:* [exclude](#exclude)

<a id="caller-created-continuation"></a>
### caller-created continuation

*(EXTENSION-CONTINUATION)* A continuation installed by an ordinary caller, who supplies the `dispatch_capability`; install checks that the caller's identity appears as a granter in that capability's chain, so a caller cannot embed authority it does not hold. — **Home:** CONTINUATION §4.2.

*See also:* [system-created continuation](#system-created-continuation), [install](#install), [writer check](#writer-check)

<a id="caller-perspective"></a>
### caller-perspective

*Also:* merge_order: caller-perspective

1. *(EXTENSION-REVISION)* *Retired in REVISION 4.0.* A former `merge_order` value. No merge orders sides by a setting: a merge a person asks for reads its sides by reachability (REVISION §5.1). — **Home:** REVISION §4.4.17 (V4).

2. *(EXTENSION-REVISION)* *Retired in REVISION 4.0.* See sense 1. — **Home:** REVISION §5.1.

*See also:* [deterministic](#deterministic), [oscillation](#oscillation), [commutativity requirement](#commutativity-requirement)

<a id="candidate"></a>
### candidate

*Also:* candidate signature, system/discovery/candidate, candidate peer, reachability candidate, candidate type, host, srflx, relay

1. *(core)* A `system/signature` in an envelope's `included` whose `target` and `signer` match the ones a check expects. A check by a named signer passes when any candidate verifies, and later steps use the candidate that satisfied it. — **Home:** core §3.5; core §5.2.

2. *(EXTENSION-DISCOVERY)* In discovery: a `system/discovery/candidate` entity recording a peer a backend observed — its backend, when it was seen, a hint of where to reach it, and once known its peer-id. It is an observation and confers no trust or authority. — **Home:** DISCOVERY §4.
   *Not to be confused with:* Not a signature candidate (the core sense), and not an admitted or trusted peer.

3. *(EXTENSION-NETWORK)* In profile selection: one entry of the ordered list of a peer's transport profiles that a consumer builds, sorted by priority then profile id, and tries in turn until one connects. — **Home:** NETWORK §6.5.1a.

4. *(EXTENSION-SIGNALING)* In the WebRTC substrate: a trickled ICE candidate in the browser's own format, carried as a structured entity with its SDP media identifiers. It is never translated to or from the protocol's own reachability candidate type. — **Home:** SIGNALING §6.5.
   *Not to be confused with:* Not the signature candidate of the core, and not the reachability candidate (host / srflx / relay) of the network extension.

*See also:* [signature](#signature), [included](#included), [successor candidate](#successor-candidate), [grant-prompt flow](#grant-prompt-flow), [watchable prefix](#watchable-prefix), [reap rule](#reap-rule), [coordination message](#coordination-message), [transport profile](#transport-profile), [address resolution](#address-resolution), [reachability candidate](#reachability-candidate)

<a id="canonical"></a>
### canonical

*Also:* canonical ECF, non_canonical_ecf, canonical form, canonical path, canonical source, canonical quiet NaN, canonical-form invariant, CHAMP-equivalent canonicalization

1. *(core)* Of a peer-id: the one `hash_type` declared canonical for each allocated `key_type`. Peer-ids in tree-path segments and operational use must be in canonical form. — **Home:** core §1.5.

2. *(core)* Of a path: the absolute form `canonicalize` returns for a path in a given frame. — **Home:** core §5.4.

3. *(core)* Of data: the authoritative source. Other peers treat the data under a peer's own namespace as canonical. — **Home:** core §1.4. ***Definition owed.***

4. *(CBOR)* Of bytes: encoded in Entity Canonical Form (ECF), the one deterministic CBOR encoding used for content hashes. A peer emits and accepts only canonical ECF at the boundary; non-canonical bytes are refused `400 non_canonical_ecf`. — **Home:** core §1.3; CBOR §4.
   *Not to be confused with:* Not RFC 8949 §4.2.1 core deterministic encoding: map keys sort length-first (RFC 8949 §4.2.3).

5. *(EXTENSION-TREE)* Of a trie: the one node layout every implementation must reach for a binding set, in which no non-root node holds fewer than four reachable entries (smaller nodes are collapsed into the parent) and bucket tuples are sorted by key. It makes the root hash independent of insert/delete history. — **Home:** TREE §3.1.

6. *(EXTENSION-TREE)* Of a tracking prefix: the prefix with any leading and trailing `/` stripped, used to build the tracked root's storage path; `/` becomes the empty string. — **Home:** TREE §3.4.1.

*See also:* [canonicalize](#canonicalize), [authoritative data](#authoritative-data), [boundary](#boundary), [trie](#trie), [bucket](#bucket), [tracked root](#tracked-root)

<a id="canonical-storage-path"></a>
### canonical storage path

*Also:* canonical path, canonical_storage_path, canonical_cert_path, same_tier_path, stored path

*(EXTENSION-IDENTITY)* The one tree path an identity attestation is bound at, computed from the attestation's own properties alone: a cert's from its mode (and contact_id); a lifecycle event's or revocation's in the audience tier of the cert its target's rotations began from. An embedded cert has none. — **Home:** IDENTITY §5.3.
*Not to be confused with:* Not core's canonical path (a path made absolute in a frame): this is where an identity statement is stored.

*See also:* [mode](#mode), [audience](#audience)

<a id="canonical-normalize"></a>
### canonical-normalize

*(EXTENSION-TREE)* The normalization applied to a relative key before it is hashed for trie routing; the routing hash input is the UTF-8 bytes of its result. TREE points to 'existing rules' and does not state the function. — **Home:** TREE §3.1. ***Definition owed.***

*See also:* [prefix-relative key](#prefix-relative-key), [hash-keyed routing](#hash-keyed-routing), [canonicalize](#canonicalize)

<a id="canonicalize"></a>
### canonicalize

*Also:* canonicalization, canonical path, NEVER_MATCH, frame

1. *(core)* The path function that makes a path absolute: a path starting with `/` passes through, a peer-relative path is prefixed with `/{peer_id}/` of the frame it is read in, and malformed input (`./`, `../`, a leading `*/`) yields the sentinel `NEVER_MATCH` rather than an error. A capability's resource patterns are canonicalized against its granter's peer-id. — **Home:** core §5.4; core §5.5a.
   *Not to be confused with:* Not path normalization in the POSIX sense (resolving `.`, `..`, symlinks): `./` and `../` are refused, and the main effect is prefixing a peer-id.

2. *(core)* Rewriting a seed policy entry from its Base58 peer-id key to its canonical hex key; the entry keeps the same authority. — **Home:** core §6.2; core §6.9a.1. ***Definition owed.***

*See also:* [absolute path](#absolute-path), [canonical](#canonical), [frame](#frame), [policy entry](#policy-entry), [Base58](#base58)

<a id="canonicalizepattern"></a>
### `canonicalize_pattern`

*(EXTENSION-HISTORY)* The history extension's function that makes a configuration pattern absolute when it is evaluated: an absolute pattern passes through, bare * becomes the local namespace, a leading * segment becomes the peer wildcard /*/…, and anything else is placed under the local peer. Stored patterns stay as written. — **Home:** HISTORY §2.2.
*Not to be confused with:* Not the core canonicalize, which this extension leaves unchanged and which rejects a leading */.

*See also:* [canonicalize](#canonicalize), [pattern](#pattern), [history-enabled path](#history-enabled-path)

<a id="cap-resource-canonicalization"></a>
### cap-resource canonicalization

*Also:* granter-frame canonicalization

*(core)* The rule that a capability's resource patterns are made absolute the same way request paths are, but against the granter's peer ID: a peer-relative pattern, including a bare `*`, names only the granter's own namespace. It applies wherever a capability's patterns are matched against a target path. — **Home:** core §5.5a.
*Not to be confused with:* Not a universal wildcard: a bare `*` in a capability never means every peer; cross-peer authority needs the leading `/` form.

*See also:* [canonicalize](#canonicalize), [absolute path](#absolute-path), [granter](#granter)

<a id="capability"></a>
### capability

*Also:* capability token, system/capability/token, cap, capability handler, system/capability

*(NTS)* A signed entity (`system/capability/token`) by which a granter gives a grantee a list of grants, optionally with an expiry and a parent it was delegated from. It is signed by the granter, and its signature is found in `included` by target-matching. — **Home:** NTS §9.11; core §3.6. ***Definition owed.***
*Not to be confused with:* Not a POSIX capability or an in-memory object reference: it is a stored, signed, content-addressed token naming grantee and granter by identity hash.

*See also:* [grant](#grant), [grantee](#grantee), [granter](#granter), [chain](#chain), [attenuation](#attenuation), [policy entry](#policy-entry), [capability handler](#capability-handler)

<a id="capability-discipline"></a>
### capability discipline

*(EXTENSION-ROLE)* The practice of not granting raw `system/tree:put` on role paths to anyone who would write outside the role handler. Capabilities are the only enforcement on raw tree writes, so a write so authorized happens and skips the handler's checks. — **Home:** ROLE §1.3a.2.

*See also:* [kernel](#kernel), [role handler](#role-handler)

<a id="capability-handler"></a>
### capability handler

*Also:* `system/capability`

*(core)* The runtime entry point for in-band capability management (`request`, `revoke`, `delegate`, `configure`). Tokens may also be delivered at connection setup without it. — **Home:** core §6.2.

*See also:* [capability](#capability)

<a id="capability-provenance"></a>
### capability provenance

*(core)* The three independent identity slots of a capability presented in a request, each checked at a different point. — **Home:** core §5.2.

<a id="capability-controlled"></a>
### capability-controlled

*(EXTENSION-REVISION)* A label the revision extension gives to per-prefix remotes and config and the global merge configuration, as opposed to public-by-convention entities. A prefix's conflict records are prefix content, readable as the prefix is. — **Home:** REVISION §12. ***Definition owed.***

*See also:* [public-by-convention](#public-by-convention), [capability](#capability)

<a id="capdenied"></a>
### `cap_denied`

*Also:* ingest-denied, ingest_cap_denied

*(EXTENSION-SUBSTITUTE)* In substitute consultation: a convention handler's answer that the consumer may not fetch at all. It aborts the whole chain. A denial only of ingesting the fetched bytes into a namespace is different: it discards the bytes and the chain advances to the next entry. — **Home:** SUBSTITUTE §3.1.

*See also:* [chain](#chain), [advance](#advance), [consult-cap](#consult-cap)

<a id="captured-environment"></a>
### captured environment

*Also:* env, capture_scope, compute/scope (captured)

*(EXTENSION-COMPUTE)* The `compute/scope` a closure carries in its `env` field: a content-addressed snapshot of the scope bindings taken when the `compute/lambda` was evaluated. It holds values, not live references to tree paths, and is written to the content store before the closure is returned. — **Home:** COMPUTE §4.4.
*Not to be confused with:* Not a live closure over mutable variables: later tree changes do not reach a captured value.

*See also:* [closure](#closure), [binding](#binding), [scope](#scope), [content store access model](#content-store-access-model)

<a id="cardinality-rule"></a>
### cardinality rule

*Also:* cardinality check

*(core)* The rule that selects the error for a resource-requiring operation from the number of effective targets: none gives `path_required`, more than one concrete target `ambiguous_resource`, and so on. It only selects the error; the subject a handler acts on must still be drawn from the effective targets. — **Home:** core §3.3; core §5.4. ***Definition owed.***

*See also:* [absent case](#absent-case), [arity guard](#arity-guard)

<a id="carried-admission"></a>
### carried admission

*Also:* system/inbox/carried, carried entity, admission record, carried_horizon_ms

*(EXTENSION-INBOX)* The only way a carried request deposited in an inbox is executed: once, at its audience, before the deadline its author signed. The inbox checks both signatures, the audience, the deadline and a horizon, refuses a request already in its admission record, records it, and dispatches it as its author's under its own capability, delivering the result by its own `deliver_to`. — **Home:** INBOX §3.2a.
*Not to be confused with:* Not ordinary inbox storage: the depositor's capability authorizes the deposit, never the carried request's execution.

*See also:* [carried request](#carried-request), [carrier](#carrier), [once](#once), [expires_at](#expiresat), [skew](#skew)

<a id="carried-request"></a>
### carried request

*Also:* carrier, carry

*(core)* A request whose `author` is not the peer of the session it arrives on. It runs under its own `capability` only, never the carrier's session grant, must carry `expires_at`, and is answered to its author only if its envelope arrives exactly as authored. — **Home:** core §4.2a.
*Not to be confused with:* Not a proxied request that inherits the proxy's authority: lending the carrier's authority would be the confused deputy.

*See also:* [unprotected request](#unprotected-request), [author](#author), [audience](#audience), [expires_at](#expiresat), [once](#once), [carrier](#carrier)

<a id="carrier"></a>
### carrier

*Also:* depositor, signaling carrier, shared carrier, carrier opacity, discovery carrier

1. *(core)* The peer that forwards a carried request on its session. It forwards the envelope as content and cannot re-sign it. — **Home:** core §3.3. ***Definition owed.***

2. *(EXTENSION-DISCOVERY)* In discovery: the channel a backend rides to meet counterparts, such as the signaling extension's keyed mailbox for the rendezvous backend. — **Home:** DISCOVERY §5.5. ***Definition owed.***
   *Not to be confused with:* Not a transport the discovered peer is later dialled over.

3. *(EXTENSION-INBOX)* In the inbox: the party that deposits a carried request in an inbox, as the content of a `receive` it authors; the request then runs only by carried admission, under its author's capability, never the depositor's. — **Home:** INBOX §2.4. ***Definition owed.***
   *Not to be confused with:* Not the carried request's author.

4. *(EXTENSION-SIGNALING)* In signaling and NAT traversal: a mutually reachable third party that carries the opaque coordination exchange between two peers who cannot yet reach each other, such as the signaling service or a relay forwarding peer. It never decodes the coordination entity, and because it is shared by many peers, reaching one peer must put only bounded load on it. — **Home:** SIGNALING §6.2; NETWORK §10.3. ***Definition owed.***
   *Not to be confused with:* Not a telecom carrier, and not the core carrier that forwards a carried request on its session.

*See also:* [carried request](#carried-request), [carried admission](#carried-admission), [rendezvous backend](#rendezvous-backend), [backend](#backend), [coordination message](#coordination-message), [bounded third-party load per peer](#bounded-third-party-load-per-peer), [live-establishment seam](#live-establishment-seam), [rendezvous](#rendezvous), [punch](#punch), [fallback](#fallback)

<a id="cas"></a>
### CAS

*Also:* conditional write, expected_hash, CAS-create, zero hash

*(core)* A `put` made conditional by `expected_hash`: absent, the write is unconditional; a non-zero hash, it succeeds only if the path is currently bound to that hash; the zero hash (CAS-create), only if the path is unbound. A failed condition returns `409 hash_mismatch`. — **Home:** core §3.9. ***Definition owed.***
*Not to be confused with:* Compare-and-swap on a tree binding, not on a memory word.

*See also:* [binding](#binding), [put](#put)

<a id="cascade"></a>
### cascade

*Also:* cascade_depth, emit cascade, revocation cascade, cascade revocation, cascade-fail, merge resolution cascade, re-derive cascade

1. *(core)* The chain of follow-on processing that writes trigger through the emit pathway, as consumers react to events. Its depth is carried as `cascade_depth` and inherited across peers; a halted cascade after a committed binding is `207`. The model is specified outside the core. — **Home:** core §6.10; core §3.11. ***Definition owed.***

2. *(core)* An extension's revocation that follows dependent grants (e.g. identity's cascade). Every such revocation writes a revocation marker. — **Home:** core §5.1. ***Definition owed.***

3. *(EXTENSION-IDENTITY)* In the identity extension, cert cascade: when a cert is revoked or retired, the certs that chain through it stop verifying, because chain walking no longer reaches the quorum through it. — **Home:** IDENTITY §4.6.
   *Not to be confused with:* Not the same extension's capability cascade (marking the local controller capabilities on revoke_attestation, core cascade sense 2), and not the emit-pathway cascade.

4. *(EXTENSION-QUERY)* Of hash references: rebuilding the entities that reference a hash when the referenced entity changes and so gets a new hash; the referrers are found through the reverse hash index. — **Home:** QUERY §11.2. ***Definition owed.***
   *Not to be confused with:* QUERY does not specify cascade operations; they are handler domain logic.

*See also:* [emit pathway](#emit-pathway), [bounds](#bounds), [revocation](#revocation), [chain walk](#chain-walk), [identity-retirement](#identity-retirement), [authority revocation](#authority-revocation), [reverse hash index](#reverse-hash-index), [hash reference](#hash-reference), [cascade halt](#cascade-halt), [three-way](#three-way)

<a id="cascade-halt"></a>
### cascade halt

*Also:* 207, Multi-Status, system/tree/partial-result, consumers_halted, cascade_warnings

*(EXTENSION-REVISION)* When an emit-pathway consumer returns a non-200 status, the remaining consumers for that event are skipped but the tree write that triggered them stays in place; the write answers 207 with a partial result naming the halting consumer. — **Home:** REVISION §6.1.
*Not to be confused with:* Not a rollback and not a WebDAV multi-resource response: the write landed; only follow-on processing stopped.

*See also:* [cascade](#cascade), [emit pathway](#emit-pathway), [auto-version](#auto-version)

<a id="cascading-membership"></a>
### cascading membership

*Also:* cascade (membership), derived_from_parent, federation cascade walk, independent membership

*(EXTENSION-GROUP)* A membership in one group that is tied, through the member entry's `derived_from_parent` field, to the member's membership in a parent group: removing the member from the parent removes this membership too. Without the field, membership is independent, which is the default. — **Home:** GROUP §7.4. ***Definition owed.***

*See also:* [member](#member), [remove_member](#removemember), [federation](#federation), [parent](#parent)

<a id="catch-all"></a>
### catch-all

*Also:* `*` rule, catch-all rule

*(EXTENSION-REGISTRY)* The name-dispatch rule whose pattern is `*`, which matches every name. Because bare names reach it, a distribution's shipped catch-all must name no backend that sends the name to a third party. — **Home:** REGISTRY §4; REGISTRY §4.1a. ***Definition owed.***
*Not to be confused with:* Not a fallback taken when nothing else matches: rules do not have an order, and a name matching no rule yields no backend.

*See also:* [broad pattern](#broad-pattern), [eligibility](#eligibility), [bare](#bare)

<a id="cause-major"></a>
### cause-major

*(core)* The order in which a frame that fails several receive-boundary causes is judged: each cause is checked over every entity or hash before the next, and the first failing cause in the fixed order (size, framing, nesting depth, non-canonical ECF, ...) is the one emitted. — **Home:** core §4.11.

*See also:* [pre-admission refusal](#pre-admission-refusal), [boundary](#boundary)

<a id="cbor"></a>
### CBOR

*Also:* CBOR tag

*(CBOR)* Concise Binary Object Representation (RFC 8949), the binary data format the protocol encodes in, restricted by Entity Canonical Form. — **Home:** CBOR §1.3.
*Not to be confused with:* Not every valid CBOR encoding is accepted: only canonical ECF.

*See also:* [canonical](#canonical)

<a id="cddl"></a>
### CDDL

*Also:* CDDL generation

*(NTS)* Concise Data Definition Language (RFC 8610). Type definitions can be used to generate CDDL schemas for validation tooling. — **Home:** CBOR §1.3; NTS §13.1.

*See also:* [CBOR](#cbor), [type definition](#type-definition)

<a id="ceiling"></a>
### ceiling

*Also:* serve bound ceiling, mint ceiling, chain_depth ceiling

1. *(core)* An upper bound on authority that a caller cannot steer past: the executing handler's grant for what it sub-dispatches and does on its own behalf, and its serve bound (`max_scope`, else its grant) for what a caller may direct it to do. — **Home:** core §1.4; core §6.8. ***Definition owed.***
   *Not to be confused with:* A ceiling is a bound, never an authority: it only narrows.

2. *(core)* At capability minting (`request`): each bound a minted token's grants and `expires_at` must stay within, namely the caller's authenticated capability and the matched policy entry. — **Home:** core §6.2. ***Definition owed.***

3. *(core)* The peer's uniform limit on continuation `chain_depth` (recommended 64), past which a continuation suspends with `bounds_exceeded`. — **Home:** core §5.9. ***Definition owed.***

*See also:* [serve bound](#serve-bound), [max_scope](#maxscope), [MIN_DEFINED](#mindefined)

<a id="cert"></a>
### cert

*Also:* certs, certificate, cert tree, cert graph

*(EXTENSION-IDENTITY)* The identity extension's word for a structural certification: an identity-cert attestation conferring a function on a peer. The certs of one identity, chained by issuer back to the quorum, form its cert tree; lifecycle statements and revocations of a cert are stored in its tier. — **Home:** IDENTITY §14.5.
*Not to be confused with:* Not an X.509 certificate: an attestation entity signed by its issuer and rooted at the identity's own quorum, though the chain resembles X.509 or PGP.

*See also:* [identity-cert](#identity-cert), [attestation](#attestation), [function](#function), [identity](#identity), [chain walk](#chain-walk)

<a id="chain"></a>
### chain

*Also:* capability chain, authority chain, cap chain, delegation chain, dispatch chain, chain_id, parent_chain_id, chain_depth

1. *(core)* Capability (delegation, authority) chain: a capability and its ancestors linked by `parent`, up to a root with no parent. Verification always walks the whole chain to the root, and when a delegated capability is used the entire chain travels in the envelope's `included`. — **Home:** core §5.5; core §5.8. ***Definition owed.***
   *Not to be confused with:* Like an X.509 chain in shape, but links are capability tokens signed by granters, not certificates signed by CAs.

2. *(core)* A flow of causally related dispatches (a handler's sub-requests, a continuation's legs), correlated by `chain_id`, an opaque single-segment id stable across the flow; a sub-chain records its parent's id in `parent_chain_id`. — **Home:** core §3.11; core §6.8. ***Definition owed.***

3. *(EXTENSION-SUBSTITUTE)* In substitution: the ordered set of substitute sources a peer consults, lowest priority number first, when its own content store misses a hash. The first entry whose bytes hash-match wins; a capability denial on the fetch aborts the chain; if every entry fails it is exhausted and the answer is a miss. — **Home:** SUBSTITUTE §1.
   *Not to be confused with:* Not a capability chain or a dispatch chain (the core senses).

*See also:* [capability](#capability), [delegation](#delegation), [attenuation](#attenuation), [bounds](#bounds), [dispatch](#dispatch), [chain-participating capability](#chain-participating-capability), [dispatch chain](#dispatch-chain), [substitute source](#substitute-source), [miss-hook](#miss-hook), [consult-cap](#consult-cap)

<a id="chain-transport"></a>
### chain transport

*Also:* chain link, bundle completeness, transport-completeness failure

*(EXTENSION-CONTINUATION)* The rule that a cross-peer continuation dispatch carries, in the envelope's `included` map, every capability of its authority chain from leaf to the root the target recognizes, a signature for every link, and the identity entity of every granter and grantee. — **Home:** CONTINUATION §4.2.
*Not to be confused with:* Not the general included-map rule, which guarantees only the entities referenced from the request's data (here, the leaf capability).

*See also:* [chain](#chain), [envelope](#envelope), [host peer](#host-peer), [re-attenuation](#re-attenuation)

<a id="chain-walk"></a>
### chain walk

*Also:* collect_authority_chain, shared chain-walk primitive, walker, walk_attesting_chain, attesting chain, find_authorizing, identity_find_authorizing

1. *(core)* The one shared procedure by which the protocol traverses a capability's authority chain. It always walks all the way to the root and never returns early. — **Home:** core §5.5.

2. *(EXTENSION-IDENTITY)* In the identity extension: the walk from a cert back through attesting references, issuer to issuer, to a top-level cert attested by the quorum. Unlike the capability chain walk it is existential — a candidate that cannot reach the quorum is passed over — and bounded at 32 attestations. — **Home:** IDENTITY §2.1; ATTESTATION §5.1.
   *Not to be confused with:* Not the core capability chain walk, which follows parent links and always walks to the root.

*See also:* [capability](#capability), [attesting / attested](#attesting-attested), [admissible](#admissible), [ended](#ended), [identity_verify_cert](#identityverifycert)

<a id="chain-error-marker"></a>
### chain-error marker

*Also:* lost-error marker, marker, system/runtime/chain-error-lost, chain-error sink

*(EXTENSION-CONTINUATION)* A passive record a peer binds in its own tree, under `system/runtime/chain-errors/`, when a step of a dispatch chain fails without the originating step seeing it. Markers are for observation only: nothing may advance, retry or react because of one. The binder must collect them after a retention window. — **Home:** CONTINUATION §3.10. ***Definition owed.***
*Not to be confused with:* Not an event or an alert: a marker triggers nothing, and subscriptions see it as ordinary tree state.

*See also:* [rejected (marker kind)](#rejected-marker-kind), [per-occurrence addressing](#per-occurrence-addressing), [step_index](#stepindex), [component-owned authority](#component-owned-authority), [timestamp-capture discipline](#timestamp-capture-discipline), [mirror-pointer pattern](#mirror-pointer-pattern), [chain-trace anomaly](#chain-trace-anomaly)

<a id="chain-participating-capability"></a>
### chain-participating capability

*(core)* A capability token that can appear as a link in an authority chain carried and re-verified away from its issuer (cross-peer dispatch chains, forwarded delegated tokens). Its signature must be discoverable at the invariant pointer path, not only in one envelope. — **Home:** core §3.5.

*See also:* [chain](#chain), [invariant pointer](#invariant-pointer), [signature](#signature)

<a id="chain-trace-anomaly"></a>
### chain-trace anomaly

*Also:* chain-trace anomaly invariant

*(EXTENSION-CONTINUATION)* A forward dispatch that completes leaving neither a `remaining_executions` decrement on the continuation nor a chain-error marker. It indicates a silent drop; tooling may flag it, the peer does nothing on detecting it. — **Home:** CONTINUATION §3.4.

*See also:* [chain-error marker](#chain-error-marker), [remaining_executions](#remainingexecutions), [forward continuation](#forward-continuation)

<a id="chained-quorum-update-ordered-writes"></a>
### chained quorum-update ordered writes

*Also:* validation atomicity, write order, ordered writes, safety invariant

*(EXTENSION-GROUP)* The rules for a `change_role` or `remove_member` that also changes the quorum: both the member entry and the quorum-update are validated before either is stored, the member entry is stored first, and a failure returns `409 chain_failed`. Single-entity atomicity plus this order is enough; no multi-entity transaction is required. — **Home:** GROUP §6.3.
*Not to be confused with:* Not a transaction: the two writes are separate, and a half-done chain leaves only the safe state (role recorded, not yet in the quorum).

*See also:* [`change_role`](#changerole), [remove_member](#removemember), [quorum-update](#quorum-update), [unified rotation flow](#unified-rotation-flow)

<a id="chainexhausted"></a>
### `chain_exhausted`

*Also:* chain exhausted

*(EXTENSION-REGISTRY)* The resolution status returned when no backend in the filtered resolver chain produces a validated binding, including when the name matches no dispatch rule. It is a refusal with no silent fallback. — **Home:** REGISTRY §4.1.

*See also:* [meta-resolver](#meta-resolver), [eligibility](#eligibility), [fail-closed](#fail-closed)

<a id="changerole"></a>
### `change_role`

*(EXTENSION-GROUP)* The group handler operation that changes a member's role. When the change moves a member into or out of the quorum (admin-set or all-members governance), it chains into a quorum-update and a fresh quorum-publish under the ordered-writes rules. — **Home:** GROUP §6.3. ***Definition owed.***

*See also:* [chained quorum-update ordered writes](#chained-quorum-update-ordered-writes), [admin set](#admin-set), [primary role](#primary-role), [unified rotation flow](#unified-rotation-flow)

<a id="channel"></a>
### channel

1. *(core)* What every connection runs over, provided by a registered channel binding that the address names. No guarantee of the protocol rests on it: requests and responses verify by their own signatures and declarations by the session proofs; a secure binding adds confidentiality, integrity and replay protection on top. — **Home:** core §4.0. ***Definition owed.***
   *Not to be confused with:* Not a Go channel or a message queue, and not a TLS session alone.

2. *(core)* The field naming a channel binding (`ecs`, `tls13`, `plain`). On `system/transport` it names the binding the peer's addresses use; absent means `ecs`. — **Home:** core §3.13. ***Definition owed.***

*See also:* [channel binding](#channel-binding), [binding](#binding), [C-0 … C-5](#c-0-c-5), [session proof](#session-proof), [address](#address), [established / establishment](#established-establishment)

<a id="channel-binding"></a>
### channel binding

*(core)* A registered document that provides the core's channel contract over one concrete protocol (`ecs`, `tls13`, `plain`). A binding is named by the address and is never negotiated. — **Home:** core §4.0a.
*Not to be confused with:* Not RFC 5056/5929 'channel binding', which is a value tying authentication to a channel; here the word names the transport-security document, and the tying value is the 'binding value'.

*See also:* [binding](#binding)

<a id="channel-identity-binding"></a>
### channel-identity binding

*(EXTENSION-SIGNALING)* The WebRTC rule that a peer verifies the offer or answer entity's signature and feeds exactly that entity's SDP to the browser, so the browser binds the negotiated DTLS certificate to the signed fingerprint. It replaces the native connectivity check for this substrate. — **Home:** SIGNALING §6.5.

*See also:* [WebRTC substrate](#webrtc-substrate), [connectivity check](#connectivity-check), [split peer](#split-peer), [signed-blob](#signed-blob)

<a id="cheap-path"></a>
### cheap path

*Also:* prefer the cheap path

*(EXTENSION-REGISTRY)* The recommended order in which a peer tries to connect: direct dial, then a reflector-and-signaling hole punch, then a data relay, then store-and-forward through an inbox relay. It is both the fastest and the cheapest order. — **Home:** REGISTRY §3b.4.

*See also:* [data_relay](#datarelay), [inbox_relay](#inboxrelay)

<a id="check"></a>
### check

1. *(core)* The handler-level check for an access that exercises a principal's authority (row 1 of the core's authority rules): its verdict is the caller's capability, with the handler's serve bound as its ceiling. — **Home:** core §6.3.

2. *(core)* The handler-level check of one path against the authority that authorized this access, chosen by whether the access serves a live caller's request. — **Home:** core §6.3.

3. *(core)* The dispatch-time check that a capability grants the requested operation on the resolved handler and resource, on all four dimensions (handler, operation, peer, resource), in one grant. It also runs before a locally-originated sub-dispatch leaves the peer. — **Home:** core §5.2; core §1.4.

*See also:* [serve bound](#serve-bound)

<a id="check-set"></a>
### check set

*(core)* A set of conformance checks that drives a requirement over the wire against a peer. — **Home:** core §9.1. ***Definition owed.***
*Not to be confused with:* Not a test suite written by the specification: the specification states what a check set must drive.

*See also:* [conformance](#conformance), [conformance vector](#conformance-vector)

<a id="checkcreatorauthority"></a>
### `check_creator_authority`

*(core)* The helper an extension uses to verify that the writer of an entity embedding a capability appears as a granter somewhere in that capability's authority chain; it returns the collected chain with the result. A broken chain is 404, a writer not in the chain 403. — **Home:** core §5.5. ***Definition owed.***

*See also:* [delegation](#delegation)

<a id="checkdelegationcaveats"></a>
### `check_delegation_caveats`

*(core)* The check, run at each link of a chain walk, that a child capability satisfies its parent's delegation caveats (`no_delegation`, `max_delegation_depth`, `max_delegation_ttl`). — **Home:** core §5.7. ***Definition owed.***

*See also:* [delegation caveats](#delegation-caveats)

<a id="checkgrantcovers"></a>
### `check_grant_covers`

*(core)* A grant-probe helper with the same scope matching as `check_permission`, for an extension that must check in advance whether a capability covers a handler, operation and target without building a synthetic EXECUTE. — **Home:** core §5.2. ***Definition owed.***

<a id="checkout"></a>
### checkout

*Also:* checkout_under_auto_version

*(EXTENSION-REVISION)* The revision operation that moves a prefix's head to a branch or a given version and rewrites the prefix's tree bindings to match that version's trie. With auto-version on, each rewrite makes a new version descending from the target. — **Home:** REVISION §4.4.12.
*Not to be confused with:* Under auto-version it is not read-only and not time travel: it writes, and it produces new versions.

*See also:* [branch](#branch), [detached HEAD](#detached-head), [auto-version](#auto-version), [intermediate version](#intermediate-version)

<a id="checkrelationship"></a>
### `check_relationship`

*Also:* in_sync, ahead, behind, diverged

*(EXTENSION-REVISION)* The comparison of a local and a remote head that returns one of four results: in_sync (the same head, or neither side has versions); ahead or behind (one head is at or behind the other, read by its [cover](#cover), or only one side has versions); or diverged (neither is at or behind the other). — **Home:** REVISION §3.4.

*See also:* [common ancestor](#common-ancestor)

<a id="checkresourcescope"></a>
### `check_resource_scope`

*(core)* The pseudocode check that a request's effective target scope lies within a grant's effective scope (its includes minus its excludes), with the grant's patterns read in the frame of its capability's granter. — **Home:** core §5.2. ***Definition owed.***

*See also:* [covers](#covers), [frame](#frame)

<a id="cherry-pick"></a>
### cherry-pick

*(EXTENSION-REVISION)* The revision operation that applies what one version changed relative to its parent onto the current state, as the caller's own write, recorded as a new version whose parent is the current head. Where a path needs a decision it takes `strategy` (`source-wins` or `target-wins`), and without one it writes nothing and answers `undecided`; it records no conflict. — **Home:** REVISION §4.4.15, §4.4.16.
*Not to be confused with:* For a merge version the caller must name which parent to diff against; there is no first-parent default.

*See also:* [revert](#revert), [three-way](#three-way)

<a id="child-capability"></a>
### child capability

*Also:* child

*(core)* In delegation, a capability issued from a parent capability; it may only narrow what the parent grants. — **Home:** core §5.6. ***Definition owed.***

*See also:* [parent](#parent), [delegation](#delegation), [attenuation](#attenuation)

<a id="child-type"></a>
### child type

*Also:* parent type

*(NTS)* A type that names another type, its parent, in `extends`; it has all of the parent's fields and may add new ones, but may not redefine any. — **Home:** NTS §5.1.

*See also:* [extends](#extends), [parent](#parent), [child capability](#child-capability), [composition](#composition)

<a id="chunk"></a>
### chunk

*Also:* system/content/chunk, payload, final chunk

*(EXTENSION-CONTENT)* A `system/content/chunk` entity holding one contiguous piece of a content's bytes in its `payload`, raw and uncompressed. It carries no position or parent; its place is its position in the blob's chunk list, so identical bytes anywhere give the same chunk hash. Only a blob's final chunk may be smaller than the minimum chunk size. — **Home:** CONTENT §2.2.
*Not to be confused with:* Not a transport fragment or HTTP chunk: a chunk is a stored, content-addressed entity, not a piece of a message.

*See also:* [blob](#blob), [chunking configuration](#chunking-configuration), [content store](#content-store), [dedup](#dedup)

<a id="chunking-configuration"></a>
### chunking configuration

*Also:* chunking, chunk_size, deduplication identity, fixed-size chunking, canonical chunking

*(EXTENSION-CONTENT)* The complete, deterministic rule for splitting content into chunks, named by a blob's `chunking` value (0 fixed-size, 1 FastCDC with its fixed table and parameters, 256 and above custom) together with its `chunk_size`, which is the exact size of non-final chunks for fixed-size and the target size for FastCDC. The pair decides chunk boundaries, so blobs deduplicate only when both match. — **Home:** CONTENT §2.1.
*Not to be confused with:* Not just an algorithm name: a FastCDC variant with a different table or normalization is a different configuration.

*See also:* [blob](#blob), [content-defined chunking](#content-defined-chunking), [converge](#converge), [dedup](#dedup)

<a id="claimed-source"></a>
### claimed source

*Also:* claimed_source_peer_id, claimed source peer

*(EXTENSION-SUBSTITUTE)* The peer whose content a missed hash is claimed to be. Substitute consultation runs only when there is one, and only sources signed by that peer are consulted; it is local context in the consulting peer, not a field of the content request on the wire. — **Home:** SUBSTITUTE §2.3. ***Definition owed.***

*See also:* [bare-hash query](#bare-hash-query), [substitute source](#substitute-source), [chain](#chain)

<a id="class"></a>
### class

*Also:* refusal class, Class A, Class B

1. *(core)* The class of pre-admission refusals: every refusal of an inbound frame before it becomes an admitted request. Membership is set by that boundary, not by the code table; every member owes a coded frame, and its code comes from its cause. — **Home:** core §4.11.

2. *(CBOR)* One of the two scopes of the encoding conformance vectors: Class A covers canonical encoding alone; Class B covers the content-addressing, identity and envelope-shape surfaces every peer shares. — **Home:** CBOR Appendix E.1.

*See also:* [pre-admission refusal](#pre-admission-refusal), [coded frame](#coded-frame), [conformance vector](#conformance-vector)

<a id="client-role"></a>
### client role

*Also:* conformance surface

*(EXTENSION-SIGNALING)* The signaling role every conformant implementation must implement: deriving keys, offering and collecting, reading buckets, and running the punch. The client role is the conformance surface; the server role is optional. — **Home:** SIGNALING §2.1.

*See also:* [server role](#server-role), [surface](#surface)

<a id="client-style-initiator"></a>
### client-style initiator

*(EXTENSION-NETWORK)* An initiator that has not shown it accepts inbound requests on its connection. The accepting end must not ping it until it sends a ping of its own, because an unsolicited request would corrupt its next read. — **Home:** NETWORK §5.0.

*See also:* [initiator / responder](#initiator-responder), [end](#end), [keepalive](#keepalive)

<a id="close"></a>
### close

*Also:* close with no byte, closing, closing a session gracefully, graceful close, system/network:close, truncated

1. *(core)* The orderly end of a session: a peer stops admitting new requests, finishes what it admitted, then sends the core's CLOSE message, which closes its direction only. A direction that ends without a received CLOSE was truncated, whatever the channel binding reports. — **Home:** core §4.0. ***Definition owed.***
   *Not to be confused with:* Not the binding's own close signal (such as TLS close_notify): only the core's CLOSE message ends a direction.

2. *(core)* Ending a session without sending a byte, used where nothing the peer could send would be authenticated as an answer, as on a transport message that fails the binding's protection or is malformed. — **Home:** core §4.0. ***Definition owed.***

3. *(EXTENSION-NETWORK)* The network handler's close operation: a best-effort graceful close that sends the peer connect:close with a reason code (shutdown, idle, error, migration) and marks the local connection record closed. The reason decides whether subscriptions are deleted (shutdown) or kept for a resume. — **Home:** NETWORK §4.4.
   *Not to be confused with:* These reason codes are not the reason values written to a peer's status (transport-error, keepalive-miss and the rest).

4. *(core)* The peer stops admitting new requests (refusing them with `503 session_closing`), answers what it already admitted, then sends CLOSE for its own direction. A drain may be cut off after a declared deadline. — **Home:** core §4.0 (Close). ***Definition owed.***

*See also:* [session](#session), [transport message](#transport-message), [coded frame](#coded-frame), [connection](#connection), [reason](#reason)

<a id="closed"></a>
### closed

*Also:* closed wrapper, closed envelope, closed bootstrap, closed namespace, closed-namespace ownership

1. *(core)* Said of the wire wrapper: a frame's envelope holds only `root` and, when non-empty, `included`; each entity directly in it holds only `type`, `data` and `content_hash`. Any other key, or an empty `included`, is refused. — **Home:** core §3.1.
   *Not to be confused with:* Not a closed type: open types still govern the fields inside `data`.

2. *(NTS)* Said of the `primitive/*` and `core/*` type namespaces: their set of types is fixed by the core specifications, and a new entry needs a core-spec change. — **Home:** NTS §2.7.

3. *(EXTENSION-ATTESTATION)* Of a namespace an extension owns (closed-namespace ownership): the subtree is that extension's, no other extension binds paths inside it, and an extension tracking state derived from it keeps that state under its own top-level namespace. — **Home:** ATTESTATION §7; ROLE §3.2; QUORUM §3.4; HISTORY header (Owned namespaces).
   *Not to be confused with:* Not a closed type namespace (a fixed set of types) or the closed wire wrapper.

*See also:* [envelope](#envelope), [open type](#open-type), [core/entity](#core-entity), [namespace](#namespace), [role handler](#role-handler)

<a id="closure"></a>
### closure

*Also:* compute/closure, closure mode, closure application

*(EXTENSION-COMPUTE)* The value produced by evaluating a `compute/lambda`: a content-addressed entity holding the parameter names, the hash of the unevaluated body, and the hash of its captured environment. Applying it with `compute/apply` in closure mode binds the arguments and evaluates the body. — **Home:** COMPUTE §2.1 (compute/lambda); COMPUTE §2.3.
*Not to be confused with:* Not re-evaluated when read: a closure stored at a tree path is returned as a value, unlike an expression.

*See also:* [captured environment](#captured-environment), [expression](#expression), [handler mode](#handler-mode), [binding](#binding)

<a id="cluster"></a>
### cluster

*Also:* system/cluster

*(EXTENSION-GROUP)* A word the group extension keeps for a planned `system/cluster` extension about coordinating a peer's runtime machines (high availability, replication, leader election) — an infrastructure concept, as opposed to a group, which is an identity. — **Home:** GROUP Terminology note.
*Not to be confused with:* Not a group: a cluster is machines, a group is an identity of several people.

*See also:* [group](#group)

<a id="co-arising"></a>
### co-arising

*Also:* co-arise, primordial

*(NTS)* The property that entities and the type system define each other: every entity has a type, and every type definition is an entity. Implementations bootstrap the bare `entity` type together with the type system rather than one before the other. — **Home:** NTS §3.1.1.

*See also:* [entity](#entity), [bootstrap](#bootstrap)

<a id="code-registry"></a>
### code registry

*(core)* The registry of content hash format codes, which owns together which code denotes which algorithm, each code's validation state (Production, Validated, Allocated, Reserved, Never allocated), and the `(format_code, digest)` address-space semantics. — **Home:** core §1.2.

*See also:* [registry](#registry), [content address space](#content-address-space)

<a id="code-slot"></a>
### code slot

*(core)* The set of `code` values an implementation emits at one response status. A row of the status table is satisfied only when every generic response at that status carries the default code, not when one wrong spelling is removed. — **Home:** core §3.3.

*See also:* [error code](#error-code), [default](#default)

<a id="code-only"></a>
### code-only

*Also:* code-only materialization, diagnostic-only fields

*(EXTENSION-COMPUTE)* How a `compute/error` is materialized: its content, and so its hash, is exactly `{code}`; `message`, `at` and `expression` are diagnostic-only and appear only in the in-flight form. Two errors with the same code are the same entity. — **Home:** COMPUTE §2.4.

*See also:* [compute/error](#compute-error), [materialized](#materialized), [in-flight representation](#in-flight-representation), [contained position](#contained-position)

<a id="coded-frame"></a>
### coded frame

*Also:* best-effort coded frame, coded, signed EXECUTE_RESPONSE

*(core)* A signed EXECUTE_RESPONSE carrying a status and `code`, which a peer must put on the wire when it refuses a frame before admitting it. Where the frame could not be decoded far enough, the peer sends one on a best-effort basis. — **Home:** core §4.11. ***Definition owed.***
*Not to be confused with:* Not a bare close: closing the connection without a coded frame is a separate failure.

*See also:* [pre-admission refusal](#pre-admission-refusal), [class](#class), [close](#close), [error code](#error-code)

<a id="collect"></a>
### collect

*Also:* system/signaling:collect, non-destructive

*(EXTENSION-SIGNALING)* The signaling operation that returns every blob at a key, oldest first, and removes nothing. A key with no bucket returns an empty list, not an error; it returns the blobs themselves, never their hashes. — **Home:** SIGNALING §4.4.
*Not to be confused with:* Not a queue receive: reading does not drain the bucket.

*See also:* [offer](#offer), [bucket](#bucket), [blob](#blob)

<a id="commit"></a>
### commit

*Also:* revision/commit, commit metadata

*(EXTENSION-REVISION)* The revision operation that builds a trie from the prefix's current, exclude-filtered tree state, stores a version whose parent is the current head, and advances the head and the active branch. — **Home:** REVISION §4.4.1.
*Not to be confused with:* Unlike a Git commit, the version records no author, time or message.

*See also:* [auto-version](#auto-version), [dedup](#dedup), [head](#head), [commit metadata](#commit-metadata)

<a id="commit-metadata"></a>
### commit metadata

*(EXTENSION-REVISION)* Author, timestamp and message are not part of a version; if kept, they are ordinary entities in the tree at paths an application chooses. — **Home:** REVISION §1.2.

*See also:* [commit](#commit)

<a id="common-ancestor"></a>
### common ancestor

*Also:* LCA, lowest common ancestor, find_common_ancestor, find-ancestor

*(EXTENSION-REVISION)* A version that is an ancestor of both of two versions. `find-ancestor` answers the one maximal common ancestor, or on a criss-cross a virtual base folded from them, the same at every peer. — **Home:** REVISION §3.3.
*Not to be confused with:* Not a merge's input: since REVISION 4.0 no merge reads a common ancestor; each path is decided by its own writes ([frontier](#frontier)).

*See also:* [graft](#graft), [`check_relationship`](#checkrelationship)

<a id="commutativity-requirement"></a>
### commutativity requirement

*Also:* commutative merge handler

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* A handler runs only in a peer's own resolution, so it need not be commutative; it needs to be deterministic in its input for two peers with one configuration to mint one hash. — **Home:** REVISION §5.1.

*See also:* [custom merge handler](#custom-merge-handler), [deterministic](#deterministic), [caller-perspective](#caller-perspective)

<a id="compare"></a>
### compare

*Also:* system/type:compare, system/type/field-comparison, system/type/field-incompatibility

*(EXTENSION-TYPE)* A structural diff of two type definitions' effective fields, listing shared fields, fields only in each, and fields with the same name but different types. — **Home:** TYPE §7.2.

*See also:* [compatible](#compatible), [effective definition](#effective-definition)

<a id="compatible"></a>
### compatible

*Also:* system/type:compatible, compatibility report, compatibility level

*(EXTENSION-TYPE)* A directional check of whether entities of one type can satisfy another, returned as a compatibility report with a level from fully compatible to incompatible. — **Home:** TYPE §7.3.
*Not to be confused with:* An incompatible result is a successful answer (status 200), not an error.

*See also:* [compare](#compare), [structural compatibility](#structural-compatibility)

<a id="compiled-handler"></a>
### compiled handler

*Also:* compiled, language-native handler

*(core)* A handler with no `expression_path`: it runs only code the peer bound into itself, rather than an expression stored in the tree. — **Home:** core §6.2.

*See also:* [compute-backed handler](#compute-backed-handler), [handler](#handler), [grant scope](#grant-scope)

<a id="completed-forward-dispatch"></a>
### completed forward dispatch

*Also:* dispatch_result.error

*(EXTENSION-CONTINUATION)* A forward dispatch that was delivered and processed, whatever status the target handler returned (including 403, 404, 500). It counts as an execution and is not retried or suspended. Only a failure to deliver or process the dispatch itself is a dispatch error. — **Home:** CONTINUATION §3.4.
*Not to be confused with:* Not 'completed successfully': a handler-level error response still completes the dispatch.

*See also:* [forward continuation](#forward-continuation), [remaining_executions](#remainingexecutions), [chain-error marker](#chain-error-marker), [suspended continuation](#suspended-continuation)

<a id="completeness"></a>
### completeness

*Also:* completeness (of a blob), verify_content, content verification

*(EXTENSION-CONTENT)* A blob is complete when every chunk it lists is present in the local content store, none is empty, and their sizes sum to its `total_size`. Implementations must agree on this verdict; chunk integrity itself is already established by each chunk's hash on receipt. — **Home:** CONTENT §3.3.

*See also:* [blob](#blob), [chunk](#chunk), [entity fidelity](#entity-fidelity), [partial-sync condition](#partial-sync-condition)

<a id="completion-contract"></a>
### completion contract

*Also:* SUCCESS / FAILURE / ANOMALY, lost marker, chain-error marker

*(EXTENSION-SUBSCRIPTION)* The three outcomes by which a chain's completion is inspected. For a chain a subscription emits: success is the write-ahead entity at the receiving inbox, failure is a lost marker the subscription engine binds under system/runtime/chain-errors/lost/, and anomaly is neither present after a matched tree change. — **Home:** SUBSCRIPTION §4.7.

*See also:* [notification](#notification), [subscription](#subscription)

<a id="completion-policy"></a>
### completion policy

*Also:* join completion policy, completion_deadline_ms, on_incomplete, fire-partial, sweep

*(EXTENSION-CONTINUATION)* The opt-in rules by which a standing join avoids waiting forever: a per-round deadline, an `on_incomplete` outcome (`abandon`, the default, or `fire-partial`), round identity, and a sweep that applies expired deadlines on any continuation operation, with no timer. — **Home:** CONTINUATION §3.5a.

*See also:* [join](#join), [round](#round), [standing continuation](#standing-continuation), [abandon](#abandon), [stitch](#stitch)

<a id="component-owned-authority"></a>
### component-owned authority

*(EXTENSION-CONTINUATION)* Authority that belongs to the component binding a chain-error marker (a named owner such as `core/chain-errors` for the dispatcher), never derived from the capability the failing caller propagated, so a marker can be recorded even when the caller's capability is what failed. How a peer realizes it is its own choice. — **Home:** CONTINUATION §3.10.7.

*See also:* [chain-error marker](#chain-error-marker), [stored authority](#stored-authority), [sentinel](#sentinel)

<a id="composition"></a>
### composition

*Also:* compose, composition over inheritance, compute graph, composition node

1. *(core)* How several extensions that consume emit-pathway events work together (ordering, delivery, cascade depth); specified outside the core. — **Home:** core §6.10. ***Definition owed.***

2. *(NTS)* Building a type from another by `extends`: the child gains every field of its parent and may add fields, with no overriding and no method dispatch. — **Home:** NTS §2.2.

3. *(NTS)* Combining entities by reference: a field holds the `system/hash` of another entity, offered as the alternative to multiple inheritance. — **Home:** NTS §5.3. ***Definition owed.***

4. *(NTS)* A user-written graph of compute expression nodes (the `compute/*` types), as opposed to protocol wrappers a handler exchanges. — **Home:** NTS §2.7.2. ***Definition owed.***

*See also:* [extends](#extends), [child type](#child-type), [consumer](#consumer), [emit pathway](#emit-pathway)

<a id="compromise-window"></a>
### compromise window

*Also:* compromise-window latency

*(EXTENSION-GROUP)* The time after a group agent's key is compromised during which other peers still recognize it as the group's. It lasts until they sync the revocation of its agent certificate. — **Home:** GROUP §10.2. ***Definition owed.***
*Not to be confused with:* Not the lifetime of the capabilities the compromised key issued: those stay valid until revoked by marker at the issuing peer, or until they expire.

*See also:* [host](#host), [revoke](#revoke), [cert](#cert)

<a id="compute"></a>
### compute

*Also:* compute extension, system/compute, compute/* expression types

*(EXTENSION-COMPUTE)* The extension that defines a minimal expression language inside the entity type system: programs are entities that the compute handler evaluates, either on request or reactively when the tree paths they read change. — **Home:** COMPUTE §1.
*Not to be confused with:* Not general compute offload or a VM: it is a small, deterministic, budgeted expression language.

*See also:* [expression](#expression), [closure](#closure), [explicit eval](#explicit-eval), [dependency](#dependency), [builtin](#builtin)

<a id="compute-backed-handler"></a>
### compute-backed handler

*Also:* expression_path, entity-native handler

*(core)* A handler whose manifest has an `expression_path`: dispatch evaluates the expression stored at that path instead of calling code compiled into the peer. — **Home:** core §3.7. ***Definition owed.***

*See also:* [compiled handler](#compiled-handler), [handler](#handler)

<a id="compute-apply"></a>
### compute/apply

*Also:* apply

*(EXTENSION-COMPUTE)* The compute expression that calls a handler operation (handler mode, with `path` and `operation`) or a closure (closure mode, with `fn`) with arguments; it has exactly one of the two. In handler mode a bare-primitive return is wrapped in `compute/result`. — **Home:** COMPUTE §2.1.

*See also:* [handler mode](#handler-mode), [closure](#closure), [dual-check](#dual-check)

<a id="compute-error"></a>
### compute/error

*Also:* how a `compute/error` is materialized

1. *(core)* The body type of an error raised while a compute-backed handler evaluates. Such errors are returned as a 200 response carrying this body; request-level and dispatch-level denials are returned as 4xx. — **Home:** core §6.6. ***Definition owed.***
   *Not to be confused with:* Not an HTTP-style error status: the response status is 200.

2. *(EXTENSION-COMPUTE)* Its content, and so its hash, is exactly `{code}`; `message`, `at` and `expression` are diagnostic-only and appear only in the in-flight form. Two errors with the same code are the same entity. — **Home:** COMPUTE §2.4.

*See also:* [compute-backed handler](#compute-backed-handler), [error code](#error-code)

<a id="compute-scope"></a>
### compute/scope

*Also:* compute/scope entity, scope binding

*(EXTENSION-COMPUTE)* The content-addressed snapshot of bindings a closure captures. Each binding is tagged by kind, and all entity bindings are resolved when the closure is applied; a missing one yields scope_unreachable. — **Home:** COMPUTE §2.3.

*See also:* [scope](#scope), [closure](#closure), [captured environment](#captured-environment)

<a id="concrete"></a>
### concrete

*Also:* concrete path, concrete target, concrete entry, concrete type, fully concrete

1. *(core)* Said of a path or target: one that is not a pattern, i.e. contains no `*`. An operation that requires a resource takes a concrete path; a single pattern target there is refused 400 malformed_resource. — **Home:** core §3.3. ***Definition owed.***

2. *(NTS)* Said of a type: one with no unresolved type parameters. Generic types are made concrete by `type_args` before validation runs. — **Home:** NTS §6.6. ***Definition owed.***

*See also:* [pattern](#pattern), [target](#target)

<a id="concurrent-multi-controller"></a>
### concurrent multi-controller

*Also:* multi-controller

*(EXTENSION-IDENTITY)* Several top-level controllers live at once under the same quorum. Each agent holds one local capability per live controller; where one controller must be chosen, the live cert with the lowest content hash is taken. — **Home:** IDENTITY §11.6.

*See also:* [resolve_controller_for_grants](#resolvecontrollerforgrants), [controller cap](#controller-cap), [top-level](#top-level)

<a id="config-operation"></a>
### config operation

*(EXTENSION-REVISION)* The only supported way to write or delete a revision config. It validates the entity and keeps the tree extension's tracking config in step with auto-version. — **Home:** REVISION §4.4.17.

*See also:* [revision config](#revision-config)

<a id="configure"></a>
### configure

*Also:* system/identity:configure, configure (identity)

*(EXTENSION-IDENTITY)* The identity handler operation that sets a peer's peer-config to a trusted quorum and initial bindings, issues one controller capability per distinct live, verified controller, and registers the identity-resolved resolver. It is the only writer of the peer's trusts_quorum. — **Home:** IDENTITY §6.
*Not to be confused with:* Not a plain settings write: at a caller's request it mints stored authority bounded by the caller's presented capability, and it withdraws nothing already granted.

*See also:* [peer-config](#peer-config), [controller cap](#controller-cap), [identity-resolved](#identity-resolved), [startup](#startup), [stored authority](#stored-authority)

<a id="configuring-party"></a>
### configuring party

*(EXTENSION-SUBSTITUTE)* The party that configures a substitute source entry on a peer. Because the entry's signature is checked at consultation time, long after the configuring request, this party must keep the source peer's signature over the entry as part of configuring it. — **Home:** SUBSTITUTE §2.1. ***Definition owed.***
*Not to be confused with:* Not the party that configures a peer's policy and grants (a separate core term).

*See also:* [substitute source](#substitute-source), [keep](#keep), [invariant pointer](#invariant-pointer)

<a id="conflict"></a>
### conflict

*Also:* conflict entity, system/revision/conflict, leaf conflict, create/create conflict, conflicts/

*(EXTENSION-REVISION)* An open [frontier](#frontier): several concurrent writes to one path, holding more than one entity, that the prefix's rule leaves open. It is recorded in the version at `.conflicts/{path}`, every peer holding the version shows it, and a person closes it by writing. — **Home:** REVISION §2.2, §3.5.

*See also:* [merge](#merge), [cascade](#cascade), [keep-both](#keep-both), [manual](#manual), [conflict entity](#conflict-entity)

<a id="conflict-entity"></a>
### conflict entity

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* The peer-local record of a pairwise merge. Its successor is the [conflict record](#conflict-record), which is in the version. — **Home:** REVISION §2.2.

*See also:* [conflict](#conflict)

<a id="conflict-record"></a>
### conflict record

*Also:* `system/revision/conflict`, `.conflicts/{path}`

*(EXTENSION-REVISION)* The record of an open conflict at a path, bound inside the prefix at `.conflicts/{path}`, shaped `{path, frontier, shown}`: every write in the path's [frontier](#frontier), by version and entity, and the entity shown. It is in the version, so every peer holding the version shows the conflict. It is computed, never written: a writing version's records are its base state's, less the units it writes. — **Home:** REVISION §2.2.
*Not to be confused with:* Not the peer-local conflict entity of REVISION 3.x, which no other peer saw.

*See also:* [conflict unit](#conflict-unit), [display](#display), [conflict](#conflict)

<a id="conflict-unit"></a>
### conflict unit

*(EXTENSION-REVISION)* A path, its [conflict record](#conflict-record) and its kept copies. A write to any member of the unit is a write to the path, and it supersedes every write in the path's frontier: deleting a kept copy or the record accepts what is shown. — **Home:** REVISION §2.2.

*See also:* [display](#display), [resolve](#resolve)

<a id="conformance"></a>
### conformance

*Also:* conformant, non-conformant

1. *(core)* A conformant peer meets every correctness and security requirement of the core; a floor-conformant peer also meets every reach requirement, so any two floor-conformant peers can always talk. — **Home:** core §9.

2. *(core)* CONFORMANCE as an algorithm status: implementations may use different logic but must reach the same allow/deny result for every input. The capability-system algorithms have this status. — **Home:** core §7.

3. *(CBOR)* For the encoding: producing the required canonical bytes, and rejecting the required non-canonical bytes, for every vector in the published fixture file. — **Home:** CBOR header.

*See also:* [floor-conformant](#floor-conformant), [conformance profile](#conformance-profile), [conformance level](#conformance-level), [conformance vector](#conformance-vector), [conformance oracle](#conformance-oracle), [conformance harness](#conformance-harness), [conformance topology](#conformance-topology), [code slot](#code-slot), [check set](#check-set)

<a id="conformance-harness"></a>
### conformance harness

*(CBOR)* The procedure each implementation runs over the encoding fixture: decode it, then for each vector encode and compare bytes, or feed bytes and expect rejection. — **Home:** CBOR Appendix E.3.

*See also:* [conformance](#conformance)

<a id="conformance-level"></a>
### conformance level

*Also:* query conformance levels, Level 1 (Core Query), Level 2 (Field Query)

1. *(NTS)* How much of the type system a peer uses, from Level 0 (type-unaware) to Level 2+ (constraint validation). Every level is a full protocol participant. — **Home:** NTS §14.1.
   *Not to be confused with:* Not protocol conformance: a Level 0 peer can be fully conformant to the core.

2. *(EXTENSION-QUERY)* Of the query extension: what an implementation claims to support. Level 1 (Core Query) is MUST: type and reverse hash indexes, `find` and `count`, capability-filtered results, cursor pagination; Level 2 (Field Query) is SHOULD and adds field indexes, field predicates and zone summaries; Level 3 is reserved. — **Home:** QUERY §1.3.
   *Not to be confused with:* Not the type-system Level 0–2+ scale: the query levels number a different set of requirements.

3. *(EXTENSION-REVISION)* Of a revision handler: full conformance implements every core and convenience operation, core conformance only the core ones; the handler must declare which. — **Home:** REVISION §11.1.
   *Not to be confused with:* Not the type-system conformance levels 0–2.

*See also:* [conformance](#conformance), [query operator](#query-operator), [find](#lookup), [core](#core)

<a id="conformance-oracle"></a>
### conformance oracle

*(core)* The tester that scores a peer against the conformance profile the peer claims; how a peer signals its profile to it is implementation-defined. — **Home:** core §9.0. ***Definition owed.***
*Not to be confused with:* Not a blockchain oracle (an external data feed).

*See also:* [conformance](#conformance), [oracle](#oracle)

<a id="conformance-profile"></a>
### conformance profile

*Also:* --profile core, `full`, full (profile), full peer, profile

*(core)* What a peer claims when it presents itself to a conformance oracle: `core` (the core protocol only, publishing exactly the core type floor and registering only core handlers) or `full` (core plus any installed extensions). It is a publication contract, not a mandate on internal architecture. — **Home:** core §9.0.
*Not to be confused with:* Not a configuration profile or a performance profile: it says which published types and handlers a peer is scored against.

*See also:* [floor-conformant](#floor-conformant), [conformance oracle](#conformance-oracle), [conformance](#conformance)

<a id="conformance-topology"></a>
### conformance topology

*(core)* Cross-peer capability provenance counts as conformant only when verified by a party that built no link of the chain. — **Home:** core §5.8.

*See also:* [conformance](#conformance)

<a id="conformance-vector"></a>
### conformance vector

1. *(CBOR)* One test case in the encoding fixture, either `encode_equal` (input and the exact bytes the encoder must produce) or `decode_reject` (bytes the decoder must reject). — **Home:** CBOR Appendix E.2.

2. *(EXTENSION-HISTORY)* In an extension specification: a named, REQUIRED test case the text describes by its setup and expected result, for example writing two configurations in both insertion orders and asserting the same one is selected each time. — **Home:** HISTORY §6.2. ***Definition owed.***

*See also:* [conformance](#conformance)

<a id="confused-deputy"></a>
### confused deputy

*Also:* confused-deputy rule, confused-deputy substitution, confused-deputy door, deputy

*(core)* A handler that spends the authority of the caller it is serving on an action it takes on its own behalf. The rule: a handler must not use the propagated caller capability in place of its own grant on a path it touches for itself. — **Home:** core §6.8.
*Not to be confused with:* The standard security term; here it names this specific substitution, with a dual rule (Row 1) forbidding the reverse.

*See also:* [credential](#credential)

<a id="connect-operation"></a>
### connect operation

*Also:* connect operations, the session's own operations, system/protocol/connect

*(core)* An EXECUTE on `system/protocol/connect` that belongs to the session itself (such as `authenticate` or `renew`). It carries no author, capability, audience or expiry, because the session already holds both peers' authenticated identities. — **Home:** core §4.2a.

*See also:* [session](#session), [renew](#renew), [connection handler](#connection-handler), [declaration](#declaration)

<a id="connect-request-connect-response"></a>
### connect-request / connect-response

*Also:* native coordination messages, system/signaling/connect-request, system/signaling/connect-response

1. *(EXTENSION-SIGNALING)* The initiator's candidate offer and the responder's candidate answer, each with a nonce, the response echoing the request's. Which peer sent the connect-request fixes the initiator and responder roles. — **Home:** SIGNALING §6.1.

2. *(EXTENSION-SIGNALING)* The native coordination messages of signaling: the initiator's candidate offer and the responder's candidate answer, each with a nonce, the response echoing the request's. Which peer sent the connect-request fixes the initiator and responder roles. — **Home:** SIGNALING §6.1.

*See also:* [coordination message](#coordination-message), [initiator / responder](#initiator-responder), [nonce](#nonce), [punch](#punch)

<a id="connect-time-request-time"></a>
### connect-time / request-time

*Also:* connect-time, request-time, two authentication boundaries

*(core)* Connect-time is the checking of a peer's identity when the session is established; request-time is the checking of each signed EXECUTE (its author, signature and capability) after that. — **Home:** core §5.2. ***Definition owed.***

*See also:* [session proof](#session-proof), [authenticate](#authenticate), [verification](#verification), [authentication boundary](#authentication-boundary), [connection handshake](#connection-handshake)

<a id="connected-suspect-disconnected"></a>
### connected / suspect / disconnected

*Also:* peer status, suspect, demotion, demote, reconnecting

1. *(EXTENSION-NETWORK)* The three values of a peer's status record, which is that peer's own view of a counterpart: connected; suspect once there is evidence of failure (a transport error, or keepalive misses) — a demotion; disconnected when a suspect peer has not reconnected by the end of a grace period. Reconnection returns it to connected. — **Home:** NETWORK §5.4a. ***Definition owed.***

2. *(EXTENSION-NETWORK)* In the network handler's status summary, a separate string vocabulary per maintained peer: connected, disconnected or reconnecting. — **Home:** NETWORK §2.8. ***Definition owed.***

*See also:* [escalation](#escalation), [failure episode](#failure-episode), [detection bound](#detection-bound), [keepalive](#keepalive)

<a id="connection"></a>
### connection

*Also:* connections, active connection, inbound-connection reuse

1. *(core)* A channel that carries EXECUTEs between two peers. A fetch that carries none, and whose every byte verifies by content hash or by its owner's signature, is not a connection. — **Home:** core §4.0.
   *Not to be confused with:* Not a TCP connection as such: the term is defined by carrying EXECUTEs; the text also uses it loosely for the session and for the transport.

2. *(EXTENSION-NETWORK)* In the network extension: the transport-level attachment (a socket, a stream) that a durable session outlives. A dropped connection is recoverable; the session resumes on the next connection with the same peer, possibly over another transport. — **Home:** NETWORK §6.1.

3. *(core)* Operational state describing one live session. It lives exactly as long as its session and is never persisted. — **Home:** core §3.13.

*See also:* [session](#session), [connect operation](#connect-operation), [channel binding](#channel-binding), [connection handler](#connection-handler), [connection pool](#connection-pool), [dispatch ladder](#dispatch-ladder)

<a id="connection-admission"></a>
### connection admission

*(core)* Bounding and refusing new connections under load, which is a SHOULD and is commonly owned by the layer below the peer. — **Home:** core §4.10(c). ***Definition owed.***

*See also:* [admission](#admission)

<a id="connection-handler"></a>
### connection handler

*Also:* system/protocol/connect, connection path

*(core)* The handler at `system/protocol/connect` that establishes and maintains a session. Requests to it are pre-authorized and carry no author or capability. — **Home:** core §6.9.

*See also:* [connection](#connection), [connect operation](#connect-operation)

<a id="connection-handshake"></a>
### connection handshake

*(core)* The exchange on `system/protocol/connect` (hello, then authenticate with session proofs) that establishes a session. It is the authentication boundary: its proof-of-possession failures are reported 401, while after establishment a verification DENY is authorization and is reported 403. — **Home:** core §8.3; core §4.6.

*See also:* [authentication boundary](#authentication-boundary), [handshake](#handshake), [connect-time / request-time](#connect-time-request-time)

<a id="connection-pool"></a>
### connection pool

*Also:* pooled

*(EXTENSION-NETWORK)* The live connections a peer keeps for reuse by later dispatches to the same peer. Pooling is implementation-defined, but a connection obtained by traversal enters the pool so every later dispatch to that peer reuses it. — **Home:** NETWORK §10.3. ***Definition owed.***

*See also:* [connection](#connection), [connectivity check](#connectivity-check), [live-establishment seam](#live-establishment-seam)

<a id="connection-authority-invariant"></a>
### connection-authority invariant

*Also:* resolution never confers connection authority

*(EXTENSION-REGISTRY)* The rule that resolving a name never admits the peer it names: a binding only supplies candidates and ways to reach them, and trust in the peer is established when it identifies itself after the connection is made. — **Home:** REGISTRY §5.1.
*Not to be confused with:* Not a statement that registry answers are trusted: an untrusted answer is safe to dial because dialing grants nothing.

*See also:* [binding](#binding), [backend](#backend)

<a id="connectivity-check"></a>
### connectivity check

*(EXTENSION-SIGNALING)* Confirming, before a punched path is treated as the peer, pooled, or carries an operation, that the party answering is the expected peer, by binding a nonce to the peer's identity. A forged address that does not lead to the real peer fails it. — **Home:** SIGNALING §7.4; NETWORK §10.3.
*Not to be confused with:* Named after the ICE connectivity check (RFC 8445 §7), which it resembles without re-specifying; here it must also verify the peer's identity.

*See also:* [live-establishment seam](#live-establishment-seam), [candidate](#candidate), [punch](#punch), [nonce](#nonce), [channel-identity binding](#channel-identity-binding), [handshake role](#handshake-role)

<a id="constraint"></a>
### constraint

*Also:* constraints, value constraint, constraint_keys, constraint narrowing

1. *(core)* In a capability grant entry: a named restriction, interpreted by the target handler, that narrows access. Delegation may add constraint keys but never remove or change them; a key the handler does not declare in `constraint_keys` makes the entry unusable for that handler. — **Home:** core §5.6.
   *Not to be confused with:* Not a general predicate language: keys are interpreted only by the handler.

2. *(NTS)* In the type system: a restriction on the values a field may hold. Constraint validation is defined by the type extension, not the core type system. — **Home:** NTS §1.3.

*See also:* [grant](#grant), [attenuation](#attenuation), [delegation caveats](#delegation-caveats)

<a id="constraint-dispatch"></a>
### constraint dispatch

*Also:* constraint type path, system/type/constraint/validate-request

*(EXTENSION-TYPE)* During validation, each constraint on a present field is sent as an ordinary request to the handler found from the constraint's type path (`system/type/constraint/min`, `app/constraint/email`, ...); there is no separate constraint mechanism. — **Home:** TYPE §2.2.

*See also:* [constraint handler](#constraint-handler), [constraint](#constraint)

<a id="constraint-handler"></a>
### constraint handler

*Also:* constraint validation

*(EXTENSION-TYPE)* A handler that implements `validate` for one or more constraint types: it receives a value and a constraint's data and returns valid or invalid with a reason. — **Home:** TYPE §1.6.

*See also:* [constraint](#constraint), [constraint dispatch](#constraint-dispatch), [standard constraint](#standard-constraint), [custom constraint](#custom-constraint), [three layers of type validation](#three-layers-of-type-validation)

<a id="consult-cap"></a>
### consult-cap

*Also:* system/capability/content-substitute-consult, three-cap composition, ctx.resource_target

*(EXTENSION-SUBSTITUTE)* The capability that decides whether a peer consults its substitute chain at all: a grant on the sources handler's `consult` operation over the target of the request that missed. It is checked first; without a matching grant the chain is not consulted and the answer is a miss. It is the first of three capabilities checked in turn, before the convention's fetch capability and content ingest. — **Home:** SUBSTITUTE §8.
*Not to be confused with:* Not a flag that any token satisfies: holding some capability is not a match.

*See also:* [chain](#chain), [fail-closed](#fail-closed), [cap_denied](#capdenied)

<a id="consultation-frequency-bound"></a>
### consultation frequency bound

*(EXTENSION-NETWORK)* A caller must not consult the live-establishment seam for the same peer at an unbounded rate: after a few consecutive consultations that yield no pooled connection it spaces later ones by a non-decreasing interval up to a cap, charged when each is started; any pooled connection resets the sequence. — **Home:** NETWORK §10.3.
*Not to be confused with:* The 'cap' is a ceiling on the interval, not a capability.

*See also:* [bounded third-party load per peer](#bounded-third-party-load-per-peer), [live-establishment seam](#live-establishment-seam)

<a id="consumed-position"></a>
### consumed position

*Also:* consumed operand, consumed

*(EXTENSION-COMPUTE)* A position in which a compute primitive reads a value to decide control flow, ordering, membership or a write location. A `compute/error` arriving in a consumed position short-circuits: the primitive's result is that error. — **Home:** COMPUTE §3.5.

*See also:* [contained position](#contained-position), [short-circuit](#short-circuit), [error-as-value](#error-as-value), [evaluation-limit codes](#evaluation-limit-codes)

<a id="consumer"></a>
### consumer

*Also:* emit pathway consumer, consumers, consumer policy, handler-aware consumer, handler-unaware consumer, consumer rules

1. *(core)* An extension, domain handler or application code registered to receive the events a tree write produces through the emit pathway. Writes to a non-default tree reach none unless some are registered for that tree. — **Home:** core §6.10.

2. *(EXTENSION-CONTENT)* The party that fetches content and decides how to read it: which descriptors to honor and which format to render. Which descriptors it honors is its own policy; the protocol only guarantees the bytes and the descriptor integrity check. A handler-aware consumer reads a domain handler's entity; a handler-unaware one sees only descriptors. — **Home:** CONTENT §5.3. ***Definition owed.***
   *Not to be confused with:* Not the core event consumer registered for tree-write events.

3. *(EXTENSION-NETWORK)* A party that reads and verifies what a peer has published about itself — its transport profiles, transport set or signed root. The network extension states its rules for these records as checks the consumer makes, never as limits on who may serve them. — **Home:** NETWORK §6.5.1c. ***Definition owed.***

4. *(EXTENSION-REGISTRY)* The party that reads a registry's published bindings and resolves names from them, and so bears the risk of stale or withheld data. Its defences are the checks it computes locally over bytes it has verified. — **Home:** REGISTRY §6a.1a. ***Definition owed.***
   *Not to be confused with:* Not the core's consumer of tree-write events.

5. *(EXTENSION-TREE)* Of a published root or trie: the party that fetches it, verifies the signature, walks the hash chain from its root, and rebuilds absolute paths from its keys. — **Home:** TREE §3.3a. ***Definition owed.***

*See also:* [emit pathway](#emit-pathway), [composition](#composition), [transport set](#transport-set), [http-poll](#http-poll), [positional authority](#positional-authority), [consumer mode](#consumer-mode), [fourth actor](#fourth-actor), [ttl](#ttl), [max_ttl](#maxttl), [published root](#published-root)

<a id="consumer-mode"></a>
### consumer mode

*Also:* Mode A1, Mode A2

*(EXTENSION-NETWORK)* One of the two ways to fetch from a static (http-poll) publisher — A1, a full peer whose dispatcher fetches and ingests on a local miss; A2, a standalone tool that is not a peer and builds the same URLs by hand. Both verify every byte by hash. — **Home:** NETWORK §6.5.5.

*See also:* [consumer](#consumer)

<a id="contact"></a>
### contact

*Also:* contacts, contact identity, contact's peer, named contact, contact_id

*(EXTENSION-IDENTITY)* A peer outside an identity that recognizes it: it caches the identity's handle and quorum-publish in a contacts entry, subscribes to the identity's public and quorum subtrees, and for a per-relationship cert reads its own relationships subtree. contact_id is that peer's system/peer identity hash. — **Home:** IDENTITY §2.3; §5.2. ***Definition owed.***
*Not to be confused with:* Not an address-book entry for a person: a contact is a peer.

*See also:* [contacts entry](#contacts-entry), [handle](#handle), [dual-subtree sync surface](#dual-subtree-sync-surface), [audience](#audience)

<a id="contacts-entry"></a>
### contacts entry

*Also:* contacts/{hex(h)}/quorum-publish, cached publish, contacts cache, cache entry

*(EXTENSION-IDENTITY)* A contact's cached quorum-publish for an identity, under system/identity/contacts/{handle}/: its anchor for judging that identity's recoveries, retirements and revocations. It is seeded only by the head of a publish chain that the handle itself signed, moves only along that chain, and moves to a new handle only where the new handle signed. — **Home:** IDENTITY §9.4.
*Not to be confused with:* Not an address book: a local cache, held by the local agent only and never propagated.

*See also:* [dead entry](#dead-entry), [handle](#handle), [quorum-publish](#quorum-publish)

<a id="contained-position"></a>
### contained position

*Also:* contain, contained set

*(EXTENSION-COMPUTE)* A position in which a compute primitive places a value without reading it, such as an element copied into an output array. A `compute/error` there flows through as an element and materializes code-only, except `budget_exhausted` and `cascade_limit`, which short-circuit everywhere. — **Home:** COMPUTE §3.5.

*See also:* [consumed position](#consumed-position), [code-only](#code-only), [evaluation-limit codes](#evaluation-limit-codes)

<a id="content-address-space"></a>
### content address space

*(core)* The space of content hashes, addressed by the pair (format code, digest). Content under different formats lives in different spaces and does not dedup or converge across them. — **Home:** core §1.2.

*See also:* [content hash (and content store, content address space)](#content-hash)

<a id="content-entity"></a>
### content entity

*(core)* An entity that is content rather than part of the wire or identity surface, such as handler results, stored data and tree nodes. It travels under its own home format. — **Home:** core §4.5a. ***Definition owed.***

*See also:* [content hash (and content store, content address space)](#content-hash)

<a id="content-hash"></a>
### content hash

*Also:* `system/hash`, content address space, content addressing, content entity, content hash (and content store, content address space), content store, content_hash, content_hash_format

1. *(core)* An entity's identity: a flat byte string whose leading varint is the format code naming encoding and hash algorithm, followed by the raw digest of the entity's `{type, data}`. Its length follows from the format; two hashes are equal only if all bytes are equal. — **Home:** core §1.2; core §2.5; core §5.3.
   *Not to be confused with:* Not a bare digest: the format code is part of the value.

2. *(core)* An entity's identity, a byte string whose leading varint names the format (encoding version and hash algorithm) and whose remaining bytes are the digest of `{type, data}`. — **Home:** core §1.2.
   *Not to be confused with:* Not a bare digest: the format code is part of the value. It covers type and data, not the wrapper.

3. *(core)* The code in the leading varint of a content hash, naming its encoding version and hash algorithm; its registry lives in core §1.2. — **Home:** core §1.2.

*See also:* [hash](#hash), [content address space](#content-address-space), [content store](#content-store), [content entity](#content-entity), [dedup](#dedup), [converge](#converge), [home format](#home-format), [entity](#entity)

<a id="content-namespace"></a>
### content namespace

*(EXTENSION-CONTENT)* The path under `system/content/` at which the system content handler is addressed (for example `system/content/public`). The namespace path is the resource a request names and a grant scopes; with no sub-path the namespace is `system/content` itself. — **Home:** CONTENT §6.4.
*Not to be confused with:* Not a peer's namespace (everything under its peer id): a content namespace is one path inside it.

*See also:* [namespace](#namespace)

<a id="content-pattern"></a>
### content pattern

*Also:* content ref, referencing entity, uniform chunking

*(EXTENSION-CONTENT)* The rule that any entity carrying binary content refers to it through a content ref, a hash naming a `system/content/blob`, never inlining the bytes; all content uses blob and chunks whatever its size. Meaning (name, media type) stays on the referencing entity. — **Home:** CONTENT §1.2.

*See also:* [blob](#blob), [chunk](#chunk), [no-metadata invariant](#no-metadata-invariant)

<a id="content-store"></a>
### content store

*(core)* The immutable, deduplicated mapping from content hash to entity, beside the mutable tree that maps paths to hashes. — **Home:** core §1.7.
*Not to be confused with:* Not a blob store keyed by a digest of raw bytes: it is keyed by entity content hash.

*See also:* [content hash (and content store, content address space)](#content-hash)

<a id="content-store-access-model"></a>
### content store access model

*Also:* content_store_access, tier 0, tree-scoped resolution, content store retention

*(EXTENSION-COMPUTE)* The tiers through which compute resolves a hash reference: entities in the request envelope's `included` map; by default, only entities bound at tree paths the evaluation's capability covers; and, with the `content_store_access` allowance, any entity in the content store. — **Home:** COMPUTE §4.2.

*See also:* [encountered-during-read](#encountered-during-read), [included](#included), [allowances](#allowances), [oracle](#oracle)

<a id="content-store-projection"></a>
### content store projection

*(EXTENSION-QUERY)* A way of organizing the one underlying content store: the tree is one projection (by path), and each query index is another (by type, by reference, by field value). — **Home:** QUERY §11.1.

*See also:* [secondary index](#secondary-index), [content store](#content-store)

<a id="content-defined-chunking"></a>
### content-defined chunking

*Also:* CDC, FastCDC, FastCDC/NC2, gear table, mask_s / mask_l, normalization level, target_size / min_size / max_size, forced boundary

*(EXTENSION-CONTENT)* Chunking that places chunk boundaries by the bytes themselves, so an edit changes only the chunks near it. The extension's recommended form is FastCDC: a gear-table rolling hash with two masks that pull chunk sizes toward a target between a minimum and maximum, cutting a forced boundary at the maximum. — **Home:** CONTENT §3.6.

*See also:* [chunking configuration](#chunking-configuration), [converge](#converge), [dedup](#dedup)

<a id="content-only-entity"></a>
### content-only entity

*Also:* content-store-only entity, non-tree-bound entity, unbound entity, pathless entity

*(EXTENSION-QUERY)* An entity held in the content store but bound at no tree path. Only a content-store event fires for it, its type-index entry has a null path, and a query returns it only under content store scope, with `path` absent. — **Home:** QUERY §3.1. ***Definition owed.***

*See also:* [tree-bound](#tree-bound), [scope](#scope), [content-store event](#content-store-event)

<a id="content-only-mirror"></a>
### content-only mirror

*(EXTENSION-NETWORK)* An http-poll publisher that serves content by hash but does not advertise a signed pointer; it has no obligation to serve a signed root's closure or to republish. — **Home:** NETWORK §6.5.3.

*See also:* [signed-root closure](#signed-root-closure), [http-poll](#http-poll)

<a id="content-store-event"></a>
### content-store event

*(core)* The event the Store step of a write fires when it adds an entity that was not already in the content store; re-storing an existing hash fires nothing. The query extension maintains most index data on it. — **Home:** core §6.10.

*See also:* [emit pathway](#emit-pathway), [tree-change event](#tree-change-event), [secondary index](#secondary-index)

<a id="content-trust"></a>
### content-trust

*(EXTENSION-SUBSTITUTE)* The rule that fetched bytes are trustworthy when they hash to the requested content hash, whoever served them. A substitute source entry additionally needs the source peer's signature, because it is a claim of authority; the bytes need only the hash. — **Home:** SUBSTITUTE §1.
*Not to be confused with:* Not transport security: TLS or a trusted server adds nothing to it.

*See also:* [trust contract](#trust-contract), [content hash](#content-hash), [substitute source](#substitute-source)

<a id="contentlayout"></a>
### content_layout

*Also:* flat, sharded-2-flat, sharded-2-4, sharded-2-2, {hash}

1. *(EXTENSION-NETWORK)* The field of an http-poll profile naming how content URLs are laid out under the content prefix: flat, or sharded by leading slices of the hash's hex. It is a closed set, and a consumer that was not given one refuses rather than guesses. — **Home:** NETWORK §6.5.4.

2. *(EXTENSION-SUBSTITUTE)* How the HTTP convention lays out content URLs under `content_url_prefix`: flat, or sharded by leading characters of the hash. `{hash}` is the hex of the full wire hash, format byte included, so the first shard is the format code and separates hash algorithms. — **Home:** SUBSTITUTE §2.2.

*See also:* [content hash](#content-hash), [format code](#format-code), [http-poll](#http-poll), [algorithm partition](#algorithm-partition)

<a id="context"></a>
### context

*Also:* {context}, role context, identity context, ctx.entity_tree, tree-agnostic

1. *(EXTENSION-ROLE)* The free-form path segment in `system/role/{context}/...` that scopes roles, assignments and exclusions. Contexts are independent: nothing in one affects another, and the whole segment is one opaque string. — **Home:** ROLE §3.2.
   *Not to be confused with:* Not an execution or request context: it is a naming scope for roles, such as `group/team-alpha`.

2. *(EXTENSION-TREE)* Of a tree: whose namespace the tree represents, one of the three parts of a tree beside its bindings and root structure. — **Home:** TREE §2.1.

3. *(EXTENSION-TREE)* A handler's context: what the runtime hands a handler, including the tree it operates on (`ctx.entity_tree`). Extensions take no tree id; which tree they act on is set by this context. — **Home:** TREE §7.5. ***Definition owed.***

*See also:* [sub-context](#sub-context), [role](#role), [template variable](#template-variable), [tree](#tree), [non-default tree](#non-default-tree), [context propagation](#context-propagation)

<a id="context-propagation"></a>
### context propagation

*Also:* inherit

*(core)* When a handler dispatches an internal sub-request, the child handler's execution context should inherit the author, caller capability, handler grant and chain id. — **Home:** core §6.8.

<a id="continuation"></a>
### continuation

*Also:* continuation advance, continuation chains, inside the evaluator

1. *(core)* The continuation extension's mechanism: a stored next step that is dispatched later under a stored `dispatch_capability`, which is checked for revocation on every advance. — **Home:** core §5.2. ***Definition owed.***

2. *(EXTENSION-COMPUTE)* For compute's reactive mode: the chain inbox delivery, tree write, re-evaluation through the dependency graph, which COMPUTE calls the continuation model; no separate continuation type is used. — **Home:** COMPUTE §7.5. ***Definition owed.***

3. *(EXTENSION-COMPUTE)* The record a tail call returns in place of recursing, naming the next expression and scope; the evaluate loop runs it without consuming depth. It never leaves `evaluate()`. — **Home:** COMPUTE §4.1. ***Definition owed.***
   *Not to be confused with:* Not the continuation extension's stored next step.

*See also:* [continuation handler](#continuation-handler), [dependency](#dependency), [continuation graph](#continuation-graph)

<a id="continuation-graph"></a>
### continuation graph

*Also:* lifecycle continuation, lifecycle subscription, lifecycle continuation graph

*(EXTENSION-NETWORK)* The subscriptions and continuations maintain-peer installs to run one peer relationship: a subscription on the peer's status, continuations that reconnect on disconnect and restore subscriptions on reconnect, and a standing backoff continuation. It is the handler's own state; release-peer removes it. — **Home:** NETWORK §4.1.1. ***Definition owed.***

*See also:* [continuation](#continuation), [maintain-peer](#maintain-peer), [backoff](#backoff), [managed namespace](#managed-namespace)

<a id="continuation-handler"></a>
### continuation handler

*Also:* continuations, continuation engine, system/continuation (handler)

*(EXTENSION-CONTINUATION)* The handler at pattern path `system/continuation`, which serves `install`, `advance`, `resume` and `abandon`. Its own grant covers managing continuation entities only; every dispatch it makes presents a separate capability. — **Home:** CONTINUATION §3.1.

*See also:* [continuation](#continuation), [install](#install), [advance](#advance), [resume](#resume), [abandon](#abandon)

<a id="controller"></a>
### controller

*Also:* controller function, controller key, controller peer, top-level controller, sub-controller, P_controller

*(EXTENSION-IDENTITY)* The identity function that holds management authority: it issues certs for agents, identifiers and sub-controllers and signs peer-config writes. A top-level controller is certified K-of-N by the quorum, a sub-controller by another controller. Controllers sign attestations and never capabilities that enter cross-peer chains. — **Home:** IDENTITY §4.2.
*Not to be confused with:* Its 'authority to delegate' is certification, not capability delegation: a remote peer never sees a controller's key as a granter.

*See also:* [controller cap](#controller-cap), [controller confinement](#controller-confinement), [function](#function), [agent](#agent), [identifier](#identifier)

<a id="controller-cap"></a>
### controller cap

*Also:* local peer→controller cap, peer-to-controller cap, local cap, controller_grants

*(EXTENSION-IDENTITY)* The capability a peer grants to a live, verified controller's key, minted by configure (one per distinct controller) for what the peer-config's controller_grants allow: granter is the local peer, with no parent and no minted_under. It is how a controller's authority reaches the peer. — **Home:** IDENTITY §6.0a.
*Not to be confused with:* Not a capability any remote peer sees: controllers stay out of cross-peer chains.

*See also:* [controller](#controller), [peer-config](#peer-config), [revocation](#revocation)

<a id="controller-confinement"></a>
### controller confinement

*Also:* operational-key confinement, confined keys, identity_confined_keys, confined_signer

*(EXTENSION-IDENTITY)* The rule that a controller key that is not handle-bearing (a four-key controller, a sub-controller, or a top-level controller under internal/) does not sign under system/identity/public/: a reader refuses such a statement there, except a revocation. A key stays in the confined set after its cert ends. — **Home:** IDENTITY §9.2.

*See also:* [controller](#controller), [handle-bearing](#handle-bearing), [entitled signers](#entitled-signers), [identity_verify_cert](#identityverifycert)

<a id="controller-cert-reachability"></a>
### controller-cert reachability

*Also:* certification reachability, reachability mechanism, shared infrastructure, constituent-published certification, embedded resolution proof, certification_unreachable

*(EXTENSION-GROUP)* The requirement, in identity-resolved signer style, that a verifier can obtain each constituent's current controller certificate in order to find the key that now speaks for that constituent. Three ways are named: the verifier runs on the constituent's own hardware (shared infrastructure), the constituent publishes the certificate where the verifier can fetch it, or the constituent attaches it to each signature (embedded resolution proof). Only the first is formalized; without reachability, verification fails closed. — **Home:** GROUP §5.6.

*See also:* [cert](#cert)

<a id="controller-event"></a>
### controller-event

*Also:* controller-events, system/identity/event, event_subkind, recovery_signal, failure_observation, tombstone

*(EXTENSION-IDENTITY)* A local-only system/identity/event entity that process_attestation emits when one of its side-effect handlers fails: recovery_signal when the failure left inconsistent state for the controller to act on (kept until cleared), failure_observation when the state stayed consistent (prunable). Success is not reported. — **Home:** IDENTITY §6.3.
*Not to be confused with:* Not a core tree-change event, and never synced to other peers.

*See also:* [process_attestation](#processattestation), [publish_attestation](#publishattestation)

<a id="convention"></a>
### convention

*Also:* convention vs structure, convention vs reservation, convention-dispatch pattern

1. *(core)* A recommended way of organizing paths and names that interoperability does not depend on; peers interoperate on shared type vocabulary, not on where data sits. — **Home:** core §1.9.

2. *(core)* Contrasted with a reservation: a rule the protocol cannot structurally enforce (such as using a handler's operation instead of a direct tree `put`), so operators who rely on it must configure grants accordingly. — **Home:** core §6.3. ***Definition owed.***

*See also:* [namespace](#namespace), [convention extension](#convention-extension), [substitute source](#substitute-source)

<a id="convention-extension"></a>
### convention extension

*(EXTENSION-SUBSTITUTE)* An extension that supplies fetch mechanics for one `substitute_type` by registering a handler at `system/substitute/<type>`. It is found by ordinary handler dispatch; an entry whose type has no installed handler yields not-found and the chain advances. The `http` convention is the one the extension defines. — **Home:** SUBSTITUTE §1.
*Not to be confused with:* Not the core sense (a non-enforced organizing practice), and not an application-tier convention.

*See also:* [convention](#convention)

<a id="converge"></a>
### converge

*Also:* content convergence, converged, convergence, convergent

1. *(core)* Said of content: two peers that author the same logical content in the same address space get the same hash, so their copies coincide. Content under different home formats does not converge. — **Home:** core §1.2. ***Definition owed.***
   *Not to be confused with:* Not CRDT or replica convergence: it is the coincidence of content hashes.

2. *(core)* Said of revocation: markers become visible to peers asynchronously, so peers may disagree until a marker reaches them; a peer bounds that window by a declared value. — **Home:** core §5.10.

3. *(EXTENSION-COMPUTE)* In reactive re-evaluation: a result is converged when its hash equals the hash already at the result path; then no tree write happens, so no further cascade is triggered. — **Home:** COMPUTE §7.2.
   *Not to be confused with:* Not replica convergence: one subgraph's result stopped changing.

4. *(EXTENSION-CONTENT)* Said of chunking: implementations that use the same chunking configuration split the same bytes into the same chunks, so their blob and chunk hashes match and peers deduplicate. Diverging from the specified table or parameters keeps interoperability but loses cross-peer deduplication for that content. — **Home:** CONTENT §3.6.

5. *(EXTENSION-REVISION)* Said of version DAGs: two peers have converged on a prefix when they hold the same head version hash. Going in decides nothing, so peers holding the same writes hold one version, in any order and any topology. — **Home:** REVISION §3.6, §7.2.
   *Not to be confused with:* Not merely equal content: the same content with different parents is a different version.

6. *(EXTENSION-TYPE)* From two or more type definitions, compute their intersection type, the minimal structure all of them can handle, and return it without storing it. — **Home:** TYPE §7.4.

*See also:* [dedup](#dedup), [content address space](#content-address-space), [revocation](#revocation), [cascade](#cascade), [chunking configuration](#chunking-configuration), [cross-link version](#cross-link-version), [reconcile](#reconcile), [convergence window](#convergence-window), [convergent mirroring](#convergent-mirroring), [convergence class](#convergence-class)

<a id="convergence-class"></a>
### convergence class

*Also:* Class 1, Class 2, Class 4, convergence classification

*(EXTENSION-TYPE)* A class in a convergence classification that this extension uses but does not define: standard constraints are Class 1 (always converge, deterministic, no coordination); custom and compute-backed constraint handlers are Class 4 (opaque to the type system), so budget and timeout limits apply. — **Home:** TYPE §5.6. ***Definition owed.***

*See also:* [standard constraint](#standard-constraint), [custom constraint](#custom-constraint)

<a id="convergence-window"></a>
### convergence window

*Also:* convergence latency, convergence framing

*(EXTENSION-IDENTITY)* The interval during which a peer that has seen a controller cert but not yet its revocation still validates capabilities the controller can no longer authorize; its length is the cross-peer propagation delay. The extension names it an adversarial surface and leaves stricter re-checks optional. — **Home:** IDENTITY §6.4.

*See also:* [converge](#converge), [revocation](#revocation), [controller](#controller)

<a id="convergent-mirroring"></a>
### convergent mirroring

*Also:* bounded amplification, convergence to latest, property (i), property (ii)

*(EXTENSION-SUBSCRIPTION)* The two properties a peer offering the mirror recipe must show over a drive of N external writes: each peer settles at most 1.5 × N writes on the mirrored path (bounded amplification), and once writes stop every mirror holds the latest entity, byte-identical to the source, even if notifications were lost (convergence to latest). — **Home:** SUBSCRIPTION §6.3.
*Not to be confused with:* Not a general eventual-consistency guarantee: two measurable bounds, binding only where mirroring is offered.

*See also:* [mirror](#mirror), [mirror recipe](#mirror-recipe), [lap](#lap), [drive](#drive), [gap detection](#gap-detection)

<a id="coordination-message"></a>
### coordination message

*Also:* coordination exchange, coordination entity, coordination deposit

1. *(EXTENSION-NETWORK)* A message of the punch-coordination protocol, through which two peers exchange candidates over a carrier. That protocol belongs to the traversal extension; candidates travel only inside these messages, never as published tree state. — **Home:** NETWORK §6.7.3. ***Definition owed.***

2. *(EXTENSION-SIGNALING)* One of the signed entities two peers exchange through a carrier to set up a direct connection: connect-request, connect-response and punch-sync natively, and the webrtc offer, answer and candidate types. Each travels inside a signed-blob, opaque to the carrier. — **Home:** SIGNALING §6.

*See also:* [candidate](#candidate), [carrier](#carrier), [connect-request / connect-response](#connect-request-connect-response), [fire_at](#fireat), [signed-blob](#signed-blob), [blob](#blob)

<a id="coral-reef"></a>
### coral reef

*Also:* coral-reef, dormancy, static registry

*(EXTENSION-REGISTRY)* A peer, such as a registry, published as static content that an ordinary origin serves while no live peer runs. Consumers read and verify it with the normal read operations, so no live registry is needed to resolve its names. — **Home:** REGISTRY §7.4.

*See also:* [fourth actor](#fourth-actor), [curated registration](#curated-registration)

<a id="core"></a>
### core

*Also:* core expression types, core path

1. *(EXTENSION-COMPUTE)* In COMPUTE: the base expression types of §2.1 (literal, the three lookups, apply, if, let, lambda), as distinct from the inline types of §2.2. — **Home:** COMPUTE §2.1; COMPUTE §10.1. ***Definition owed.***
   *Not to be confused with:* Not the core protocol.

2. *(EXTENSION-REGISTRY)* In a service advertisement, the core path is the reflector and signaling services a peer needs to set up a direct connection, as opposed to the optional data and inbox relays. — **Home:** REGISTRY §3b. ***Definition owed.***
   *Not to be confused with:* Not the core protocol.

3. *(EXTENSION-SIGNALING)* In signaling: the single implementation of the three verbs, which each surface fronts without redefining it. — **Home:** SIGNALING §2.2. ***Definition owed.***
   *Not to be confused with:* Not the core protocol, which the same document also calls the core.

4. *(core)* A peer that implements the core protocol only, publishes the core type floor and no other types, and registers no extension handlers. — **Home:** core §9.0.

5. *(NTS)* The closed set of shapes at the entity boundary, `core/entity` and `core/envelope`. — **Home:** NTS §2.7.

*See also:* [core protocol](#core-protocol), [core type floor](#core-type-floor), [core handlers](#core-handlers), [expression](#expression), [cheap path](#cheap-path), [surface](#surface), [core operation](#core-operation)

<a id="core-handlers"></a>
### core handlers

*(core)* The handlers every peer registers. The text lists them as four MUST-implement handlers (`system/tree`, `system/handler`, `system/capability`, `system/protocol/connect`), with `system/type` a SHOULD. — **Home:** core §9.0. ***Definition owed.***

*See also:* [core](#core)

<a id="core-operation"></a>
### core operation

*Also:* convenience operation, core (MUST), convenience (SHOULD)

*(EXTENSION-REVISION)* Core operation, of an extension: one that provides structural mechanism and must be implemented, as opposed to a convenience operation, which is composed from core and tree operations and should be. — **Home:** REVISION §4.2.
*Not to be confused with:* Unrelated to the core protocol: here 'core' is the extension's own required tier.

*See also:* [conformance level](#conformance-level)

<a id="core-protocol"></a>
### core protocol

*(core)* The substrate that provides the live hooks (register, dispatch, emit, capability, connect); everything above it is optional and replaceable. — **Home:** core §9.
*Not to be confused with:* Not a kernel: the normative text says core, never kernel.

*See also:* [core](#core), [kernel](#kernel)

<a id="core-type-floor"></a>
### core type floor

*(core)* The fixed list of types a `core`-profile peer must publish at `system/type/*`. — **Home:** core §9.5.

*See also:* [core](#core)

<a id="core-entity"></a>
### core/entity

*Also:* materialized entity, materialized form

*(NTS)* The type of an entity in its materialized form `{type, data, content_hash}`, once a content hash has been resolved into a slot. Field specs use it to require that a slot holds a real entity, not raw CBOR. — **Home:** NTS §8.1.
*Not to be confused with:* Not the bare `entity` type, which is the abstract structural root `{type, data}`.

*See also:* [entity](#entity), [co-arising](#co-arising), [envelope](#envelope)

<a id="corpus"></a>
### corpus

*Also:* vector corpus

*(CBOR)* The encoding conformance-vector set, identified by its directory name and the sha256 of its artifact, with no version stamp. — **Home:** CBOR Appendix E.2.

*See also:* [conformance vector](#conformance-vector), [cross-blessing](#cross-blessing)

<a id="count"></a>
### count

*Also:* system/query:count

*(EXTENSION-QUERY)* The exact number of entities matching a query expression, after capability filtering; paging and ordering fields are ignored. — **Home:** QUERY §5.3.

*See also:* [find](#lookup), [total](#total), [query expression](#query-expression)

<a id="cover"></a>
### cover

*(EXTENSION-REVISION)* Of a version: itself, for a writing version; for a [derived version](#derived-version), the writing versions under its parents that no other one there descends from. A version is at or behind a head when every member of its cover is that head or an ancestor of it, and a sync merge's version is a function of the cover of the two heads. — **Home:** REVISION §3.4, §3.6.
*Not to be confused with:* Not the verb in REVISION §6.1, where a config *covers* a required subtree.

*See also:* [sync merge](#sync-merge), [check_relationship](#check_relationship)

<a id="covers"></a>
### covers

*Also:* is_covered_by, cover, covered, coverage check

*(core)* A pattern covers a path or pattern when the path matches it after the pattern is canonicalized in the frame of the party it belongs to; a set covers the input when some pattern in it does. — **Home:** core §5.2.

*See also:* [pattern](#pattern), [frame](#frame)

<a id="crdt"></a>
### CRDT

*Also:* CRDT-style, CRDT contract, CRDT collaborative editing mode

1. *(EXTENSION-REVISION)* In this extension, a merge algorithm a custom merge handler may run in a peer's own resolution; it returns a normal entity, bound as a write, and no CRDT metadata is stored. — **Home:** REVISION §1.2, §5.4.
   *Not to be confused with:* Not a replicated data type kept in storage.

2. *(EXTENSION-REVISION)* 'CRDT-style' or the CRDT contract: the auto-version mode, in which every write produces a version and peers' DAGs converge by exchanging entities, so going back to an old state is a forward edit. — **Home:** REVISION §6.1. ***Definition owed.***

*See also:* [auto-version](#auto-version), [custom merge handler](#custom-merge-handler), [converge](#converge)

<a id="credential"></a>
### credential

*Also:* presented credential, target-minted credential

*(core)* A capability minted by a target peer naming this peer as grantee, presented on an outbound sub-dispatch. It relaxes only the `peers` dimension of the handler's grant; it is not a grant, and the handler's own grant still decides the other three dimensions. — **Home:** core §1.4.
*Not to be confused with:* Not a login credential or bearer secret: it adds no authority of its own beyond the peers dimension.

*See also:* [grant](#grant), [confused deputy](#confused-deputy), [dimension](#dimension)

<a id="cross-blessing"></a>
### cross-blessing

*Also:* cross-bless, cross-impl byte-equality, locked

*(CBOR)* The publication step for encoding vectors: every implementation encodes each input, the bytes are compared across implementations, and a vector's canonical bytes are fixed only when all agree; the spec, not a majority, arbitrates. — **Home:** CBOR Appendix E.4. ***Definition owed.***

*See also:* [conformance vector](#conformance-vector), [corpus](#corpus)

<a id="cross-content-address-space-identity"></a>
### cross-content-address-space identity

*Also:* two content-address-space deployment, two-address-space case

*(core)* One identity named under more than one content hash format at once. The core does not forbid it but leaves it out of scope: one format is active per connection. — **Home:** core §1.5.

*See also:* [content address space](#content-address-space), [home format](#home-format)

<a id="cross-link-version"></a>
### cross-link version

*Also:* cross-link merge

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* The one-root case of the sync merge: a [derived version](#derived-version) whose root its parents share. — **Home:** REVISION §3.6, §4.4.4 invariant (3).

*See also:* [oscillation](#oscillation), [converge](#converge), [merge](#merge)

<a id="cross-peer"></a>
### cross-peer

*Also:* cross-peer dispatch, cross-peer-relevant chain, cross-peer reference

1. *(core)* Involving more than one peer, especially where a value built at one peer is checked at another; distinctions that coincide on one peer separate there. — **Home:** core §5.8. ***Definition owed.***

2. *(EXTENSION-COMPUTE)* Of a reference in a compute expression: a tree path in another peer's namespace that is held in the local tree, kept current by subscription or inbox, and read locally; it is never fetched across the peer boundary. — **Home:** COMPUTE §2.1 (compute/lookup/tree).
   *Not to be confused with:* Not a remote pointer dereferenced over the network.

*See also:* [cross-peer seam](#cross-peer-seam), [cross-peer chain-construction site](#cross-peer-chain-construction-site), [identity collapse](#identity-collapse), [conformance topology](#conformance-topology), [absolute path](#absolute-path)

<a id="cross-peer-chain-construction-site"></a>
### cross-peer chain-construction site

*(core)* Any place that builds a capability authority chain for an EXECUTE that may be sent to, and re-verified by, a peer other than the builder. Such sites are registered. — **Home:** core §5.8.

*See also:* [cross-peer](#cross-peer), [conformance topology](#conformance-topology)

<a id="cross-peer-seam"></a>
### cross-peer seam

*(EXTENSION-NETWORK)* A point where two conformant readings of a rule lead peers to different observable behaviour, so the divergence shows only between peers. The text pins such points as MUSTs. — **Home:** NETWORK §6.7.1. ***Definition owed.***
*Not to be confused with:* Not a test-substitution point in code.

*See also:* [seam](#seam), [cross-peer](#cross-peer)

<a id="crossing-retry"></a>
### crossing retry

*(EXTENSION-SIGNALING)* One more simultaneous-open dial at the counterpart's already-known address within the current crossing window. It costs only the two peers, is tuned locally, and must not be cut to satisfy the exchange-attempt budget. — **Home:** SIGNALING §7.2.1.

*See also:* [exchange](#exchange), [punch](#punch), [simultaneous open](#simultaneous-open)

<a id="ctx-capability"></a>
### `ctx.capability`

*Also:* evaluation capability, capability the evaluation runs under

*(EXTENSION-COMPUTE)* The capability an evaluation runs under, against which its tree reads, dispatches and stores are checked: the caller's capability for explicit eval, the installation grant for reactive re-evaluation, and the handler's grant for entity-native handler dispatch. — **Home:** COMPUTE §2.1; COMPUTE §4.1.
*Not to be confused with:* Not `caller_capability`, the original external caller's capability carried unchanged down a chain.

*See also:* [dual-check](#dual-check), [explicit eval](#explicit-eval), [serve bound](#serve-bound)

<a id="curated-registration"></a>
### curated registration

*Also:* curated registry, static registry

*(EXTENSION-REGISTRY)* Registration by which a registry's operator decides what the registry signs and issues bindings with its own tooling, with no protocol for outside requests. — **Home:** REGISTRY §6a.8.

*See also:* [live](#live), [binding](#binding)

<a id="current-signer-set"></a>
### current signer set

*Also:* current set, current_signer_set, current-set check

*(EXTENSION-QUORUM)* A quorum's effective signers and threshold at a time, found by walking its verified quorum-update chain forward from the quorum entity and resolving each member once by the quorum's signer-resolution mode. A forked chain determines no set. — **Home:** QUORUM §4.2.
*Not to be confused with:* Not the signers a cached quorum-publish names: those are a snapshot, used as written and never resolved again.

*See also:* [as_of](#asof), [quorum](#quorum), [identity-resolved](#identity-resolved)

<a id="cursor"></a>
### cursor

*Also:* pagination, live pagination, has_more, since, resumability

1. *(EXTENSION-QUERY)* In a query result: an opaque, implementation-defined string returned for fetching the next page. It is tied to that query's expression and ordering, may expire, and an expired or foreign cursor is rejected (400). Pages are live: each reflects the tree at the time it is requested. — **Home:** QUERY §4.3.
   *Not to be confused with:* Not a server-side snapshot: entities added or removed between pages change later pages.

2. *(EXTENSION-RELAY)* An opaque value a relay returns from `system/relay:poll`; passing it back as `since` continues the poll. Its ordering is the relay's choice; the only contract is that the poll makes progress and eventually drains the namespace without loss or unbounded repetition. — **Home:** RELAY §4.2.
   *Not to be confused with:* Not a FIFO queue position: no order is promised.

*See also:* [find](#lookup), [query expression](#query-expression), [store-entry](#store-entry), [namespace](#namespace)

<a id="custom-constraint"></a>
### custom constraint

*Also:* compute-backed constraint, custom constraint handler

*(EXTENSION-TYPE)* A constraint type evaluated by a handler a user registers, not by the standard constraint handler. It is dispatched the same way; its behavior is opaque to the type system, so budget and timeout limits apply. A compute-backed constraint is one such handler. — **Home:** TYPE §1.6.

*See also:* [constraint handler](#constraint-handler), [standard constraint](#standard-constraint), [convergence class](#convergence-class)

<a id="custom-merge-handler"></a>
### custom merge handler

*Also:* merge handler, strategy: "handler", handler (strategy), merge driver, dispatch_merge_handler, merge-request, merge-response

*(EXTENSION-REVISION)* A handler named in a peer's own merge config by strategy 'handler' plus a handler path. It runs only in that peer's own resolution, handed exactly two concurrent entities in content order and at most one base, and returns a merged entity, bound as a write, or declines. A rule record that names one is skipped. — **Home:** REVISION §2.3, §5.1, §5.3.
*Not to be confused with:* It runs under the merging caller's capability, never the revision handler's grant or the config author's.

*See also:* [commutativity requirement](#commutativity-requirement), [cascade](#cascade), [dispatch authority](#dispatch-authority)

<a id="d-section"></a>
## D

<a id="data"></a>
### data

*Also:* DATA message, data field, data payload, typed payload

1. *(core)* The `data` field of an entity: its typed payload. Together with `type` it is what the content hash covers; open types govern its fields. — **Home:** core §3.1. ***Definition owed.***

2. *(core)* DATA, a transport message type (0x01) whose body is bytes of the frame stream; the other type is CLOSE. — **Home:** core §4.0.

*See also:* [entity](#entity), [close](#close), [transport message](#transport-message), [open type](#open-type), [data-field position](#data-field-position)

<a id="data-field-position"></a>
### data-field position

*(CBOR)* Any position inside an entity's `data`, at any depth, where for example CBOR tags are forbidden. — **Home:** CBOR §6.3. ***Definition owed.***

*See also:* [data](#data)

<a id="data-plane-primitive"></a>
### data-plane primitive

*Also:* named handler operation

*(EXTENSION-TREE)* Said of `put`: it writes a binding and fires the emit pathway, without going through other handlers or checking that `data` is a valid instance of its type. It still admits the value as an entity and checks its hash. — **Home:** TREE §2.2a.

*See also:* [emit pathway](#emit-pathway)

<a id="datarelay"></a>
### data_relay

*Also:* data relay, data_relay policy, members, metered, open

1. *(EXTENSION-REGISTRY)* A TURN or relay endpoint that carries a connection's data when a direct hole punch fails. Its `policy` (open, members or metered) says who may use it; only `open` is usable, since no way to authenticate a peer to a relay is specified. — **Home:** REGISTRY §3b.0; REGISTRY §3b.0a.

2. *(EXTENSION-REGISTRY)* An optional service a deployment advertises: a TURN or relay endpoint that carries a connection's data when a direct hole punch fails. Its `policy` (open, members or metered) says who may use it; only `open` is usable, since no way to authenticate a peer to a relay is specified. — **Home:** REGISTRY §3b.0; REGISTRY §3b.0a.

*See also:* [inbox_relay](#inboxrelay), [cheap path](#cheap-path), [endpoint](#endpoint), [deployment](#deployment)

<a id="dead-entry"></a>
### dead entry

*Also:* live entry, expired entry, identity_entry_is_dead, anchor_dead, dead

1. *(core)* A capability policy entry that has expired, or whose `minted_under` has expired or been revoked. It still matches its peer and grants nothing: it keeps its restrictions (it suppresses the `default` entry, its `ttl_ms` still sets token lifetime) and loses its allowances. — **Home:** core §4.4.

2. *(EXTENSION-IDENTITY)* In the identity extension: a contacts entry whose cached quorum-publish its quorum has revoked. It is kept, anchors no recovery and no re-seed, still lets a retirement or revocation by that quorum apply, and is replaced only by a successor linking to it or by a same-quorum head the handle signed. — **Home:** IDENTITY §3.6; §9.4.
   *Not to be confused with:* Not the core capability policy dead entry.

*See also:* [policy entry](#policy-entry), [default](#default), [contacts entry](#contacts-entry)

<a id="deciding-members"></a>
### deciding members

*(EXTENSION-REVISION)* At a path: the members of a [cover](#cover) that hold every write in the path's frontier, or every member where none does. Where every deciding member binds one entity and none binds a record, the state at the path is that binding, and no frontier is read. — **Home:** REVISION §3.5.

<a id="decision-states"></a>
### decision states

*Also:* pending_review, approved, denied, pending-binding status

*(EXTENSION-REGISTRY)* The three states of a queued registration request: pending review, approved or denied. A deny is recorded as a new denied head reachable through the by-request pointer, never by deleting the entry, so a requester can tell denied from never received. — **Home:** REGISTRY §6a.9.3.

*See also:* [by-request pointer](#by-request-pointer), [approve-request](#approve-request), [deliver or signal](#deliver-or-signal)

<a id="declaration"></a>
### declaration

*Also:* declarations, declare, connect declaration

1. *(core)* A peer's connect declaration: the responder's `hello` or the initiator's `authenticate`, stating its protocols, formats, key types and limits. The session proof covers it by content hash. — **Home:** core §4.6. ***Definition owed.***

2. *(EXTENSION-CONTENT)* Of a descriptor: one publisher's statement of a way a blob can be consumed. It claims no authority; to vouch for it, a peer layers an attestation over it. — **Home:** CONTENT §2.4.
   *Not to be confused with:* Not a connect declaration; and not an attestation.

*See also:* [hello](#hello), [authenticate](#authenticate), [session proof](#session-proof), [channel binding](#channel-binding), [skew](#skew), [declared](#declared), [attestation](#attestation)

<a id="declared"></a>
### declared

*Also:* declared bound

*(core)* A limit or property a peer or a channel binding states publicly, in its documentation or its `hello`, and must then honor — for example a declared bound on nesting depth. — **Home:** core §4.10. ***Definition owed.***

*See also:* [declaration](#declaration)

<a id="declared-form"></a>
### declared form

*Also:* has_declared_form, in_declared_form, canonical-form table

*(core)* For a key type, the one peer-id form the canonical-form table fixes: its canonical hash type and the digest length that hash type fixes. A peer-id whose digest has any other length names no key. — **Home:** core §5.2. ***Definition owed.***

*See also:* [key_type](#keytype)

<a id="decodes"></a>
### decodes

*Also:* well-formed, well-formedness, does not decode, decode_peer_id

1. *(core)* Bytes 'decode' when they are well-formed CBOR in the sense of RFC 8949 §3. Bytes that do not are refused as invalid_request; bytes that decode but are not canonical are non_canonical_ecf. — **Home:** core §4.7.

2. *(core)* Said of a peer-id string: whether its Base58 form parses into key type, hash type and a non-empty digest. Decoding does not check the form. — **Home:** core §7.4.

*See also:* [declared form](#declared-form)

<a id="dedup"></a>
### dedup

*Also:* deduplication, deduplicated, dedups, content deduplication

1. *(core)* Because entities are stored by content hash, the content store holds one copy of an entity however many paths or peers bind it. Dedup holds only within one content address space. — **Home:** core §1.7. ***Definition owed.***
   *Not to be confused with:* Not chunk- or block-level deduplication of raw bytes: the unit is the whole entity, and type is part of its hash.

2. *(EXTENSION-REVISION)* Of versions: a commit or an auto-version write makes no new version when the new trie root equals the current head's root; the head is left as it is. — **Home:** REVISION §6.2.
   *Not to be confused with:* Not content-store dedup of identical entities.

*See also:* [content store](#content-store), [content address space](#content-address-space), [converge](#converge), [auto-version](#auto-version), [commit](#commit), [deletion marker](#deletion-marker)

<a id="default"></a>
### default

*Also:* default value, default entry, default-for-unknown-peers

1. *(core)* The default policy entry, at the literal path segment `default`: the capability policy used for any authenticated peer with no entry of its own. — **Home:** core §6.2.

2. *(NTS)* On a field spec: the value a field takes when absent. It is applied when the entity is processed, never in encoding, so an absent field and the default written explicitly are different entities with different hashes. — **Home:** NTS §4.2.

*See also:* [code slot](#code-slot), [policy entry](#policy-entry), [dead entry](#dead-entry), [default code](#default-code)

<a id="default-code"></a>
### default code

*(core)* The `code` a status-table row names; it is mandatory for the generic case at that status, when no more specific defined code applies. — **Home:** core §3.3.

*See also:* [default](#default), [code slot](#code-slot), [error code](#error-code)

<a id="default-tree"></a>
### default tree

*(EXTENSION-TREE)* The tree a peer has before any extension, which handler dispatch operates on and which tree operations target when no `tree_id` is given. It cannot be destroyed; otherwise it is structurally like any other tree. — **Home:** TREE §2.3.

*See also:* [non-default tree](#non-default-tree), [tree](#tree)

<a id="delegation"></a>
### delegation

*Also:* delegate, delegated, delegator, delegation chain

1. *(core)* Issuing a child capability from a parent one the issuer holds, granting no more than the parent; the links form a delegation chain that is verified back to its root. — **Home:** core §5.6. ***Definition owed.***
   *Not to be confused with:* Not only passing authority to another party: the core's `delegate` operation is self-attenuation only, with grantee the caller.

2. *(core)* The `delegate` operation of the capability handler: it returns, inline, a child capability for the caller whose grants are a subset of the parent's. — **Home:** core §3.6. ***Definition owed.***

3. *(EXTENSION-INBOX)* In the inbox: handing a received message to the continuation handler's `advance` operation when a continuation waits at the inbox path. — **Home:** INBOX §3.3.
   *Not to be confused with:* Not capability delegation (the core sense, which the same document uses in §5.2 for deliver tokens).

*See also:* [attenuation](#attenuation), [delegation caveats](#delegation-caveats), [child capability](#child-capability), [parent](#parent), [capability](#capability), [chain walk](#chain-walk), [continuation](#continuation), [inbox](#inbox)

<a id="delegation-caveats"></a>
### delegation caveats

*(core)* Fields that limit how a capability may be delegated further (such as maximum depth and maximum lifetime), distinct from resource-level constraints. — **Home:** core §5.7.
*Not to be confused with:* Not macaroon caveats (arbitrary predicates): a small fixed field set.

*See also:* [delegation](#delegation)

<a id="delegation-chain-depth"></a>
### delegation chain depth

*(core)* The number of parent links walked from a presented capability toward its root. Collection stops with an error past `max_depth` (64 by default), and a chain over the configured maximum is refused with `400 chain_depth_exceeded`. — **Home:** core §5.5, §4.10(b).

*See also:* [depth](#depth)

<a id="delete-vs-edit-conflict"></a>
### delete-vs-edit conflict

*Also:* edit-vs-delete, deletion-vs-entity, edit-vs-edit conflict, deletion-vs-deletion

*(EXTENSION-REVISION)* A [frontier](#frontier) holding a delete and an edit. In versions a deletion is a binding to the deletion marker, not an absence; deletion_resolution decides the outcome. — **Home:** REVISION §2.3, §5.1.
*Not to be confused with:* keep-both does not apply to it; and two deletions of the same path are not a conflict, since markers have one hash.

*See also:* [conflict](#conflict), [deletion_resolution](#deletionresolution), [deletion marker](#deletion-marker), [keep-both](#keep-both)

<a id="deletion-marker"></a>
### deletion marker

*Also:* system/deletion-marker, marker, marker-bind

*(NTS)* A zero-field entity (`system/deletion-marker`) bound at a path in a version's trie to record that the path was intentionally deleted between the version's parent and the version; it is never bound in the live tree. Binding it fires a 'modified' event, not 'deleted'. — **Home:** NTS §4.9.
*Not to be confused with:* Not an unbind: the path stays bound, to the marker, whose hash differs per content hash format; and not a permanent tombstone in the CRDT sense.

*See also:* [emit pathway](#emit-pathway), [content address space](#content-address-space), [tree](#tree)

<a id="deletionresolution"></a>
### deletion_resolution

*Also:* deletion-wins, preserve-on-conflict, three-way-fallthrough

*(EXTENSION-REVISION)* A merge-config field choosing the outcome of a delete-vs-edit conflict: preserve-on-conflict (the default; the edit wins), deletion-wins, three-way-fallthrough (an open conflict, recorded), deterministic (lowest hash wins) or a handler path, which only a peer's own resolution reads; lww and keep-both are refused. — **Home:** REVISION §2.3.
*Not to be confused with:* Neither default is lossless: preserve-on-conflict drops the delete, deletion-wins drops the edit.

*See also:* [delete-vs-edit conflict](#delete-vs-edit-conflict), [deletion marker](#deletion-marker), [deterministic](#deterministic)

<a id="deliver-or-signal"></a>
### deliver or signal

*(core)* For every request it admits, a peer must either complete it and respond or send an explicit failure; silently dropping an admitted request is non-conformant. — **Home:** core §4.9.

*See also:* [delivery](#delivery)

<a id="deliverto"></a>
### deliver_to

*Also:* chain link, delivery spec

*(EXTENSION-CONTINUATION)* The field of a continuation or request naming where the result of the dispatch it causes should be delivered next — the link to the next step of a chain. When set, the dispatched request also carries a `deliver_token` authorizing that one delivery. — **Home:** CONTINUATION §2.1.

*See also:* [on_error](#onerror), [servicing peer](#servicing-peer), [forward continuation](#forward-continuation)

<a id="deliveruri"></a>
### `deliver_uri`

*Also:* delivery spec, deliver_operation

*(EXTENSION-SUBSCRIPTION)* The inbox path a subscription's notifications are sent to, taken from the subscribe request's deliver_to and stored on the subscription entity together with the operation to call (normally receive). It is used unchanged as each delivery's resource target and may name another peer's inbox. — **Home:** SUBSCRIPTION §2.1, §4.2. ***Definition owed.***

*See also:* [third-party delivery](#third-party-delivery), [subscription](#subscription)

<a id="delivery"></a>
### delivery

*Also:* system/delivery-spec, system/inbox/delivery, delivery URI, inbox URI, delivery construction, delivery failure, pull-via-subscription, inbox push

1. *(EXTENSION-INBOX)* In the inbox: the `receive` EXECUTE a handler constructs, after the original request has ended, to send a deferred result to the `deliver_to` URI, signed by the handler peer and authorized by the deliver token; its payload is a `system/inbox/delivery` carrying the original request id, the status and the result entity. A delivery that is discarded, for example because the token expired before it could be sent, has failed. — **Home:** INBOX §4.1. ***Definition owed.***

2. *(EXTENSION-ROLE)* How a newly issued role-derived capability reaches its assignee after `re-derive`. It must go by a named mechanism: by default the assignee subscribes to its assignment subtree and picks it up by sync; optionally it is pushed to the assignee's inbox. — **Home:** ROLE §5.5.

3. *(core)* A delivery credential, issued under the authority of the peer that owns the target inbox, presented when a delivery is dispatched. — **Home:** core §1.4. ***Definition owed.***

*See also:* [inbox](#inbox), [deliver_to](#deliverto), [deliver or signal](#deliver-or-signal), [receive](#receive), [accept](#accept), *re-derive*, [role-derived capability](#role-derived-capability), [asynchronous result delivery](#asynchronous-result-delivery)

<a id="demand"></a>
### demand

*Also:* demanded, demanded subgraph, error-driven demand

*(EXTENSION-COMPUTE)* The part of an expression graph that evaluation actually reaches: an untaken `compute/if` branch, and anything after a short-circuiting error, is not demanded. An alternate engine must evaluate exactly what the reference demands, no more and no less. — **Home:** COMPUTE §11.2. ***Definition owed.***
*Not to be confused with:* Not request demand or load; and 'subgraph' here is part of the expression graph, not an installed subgraph.

*See also:* [alternate engine](#alternate-engine), [short-circuit](#short-circuit), [materialized-boundary equivalence](#materialized-boundary-equivalence)

<a id="demultiplex"></a>
### demultiplex

*Also:* demultiplexing, demultiplexing key

*(core)* Routing each inbound frame on a session by its root type and, for a response, to the request it answers. Responses are routed by `request_id` whatever order they arrive in, and are accepted only by their `request` field, which names the envelope of the request answered. — **Home:** core §4.1, §6.11.

*See also:* [session](#session), [EXECUTE_RESPONSE](#executeresponse)

<a id="deny"></a>
### DENY

*Also:* ALLOW, AUTHZ_DENY

*(core)* The negative verdict of capability verification: the request is not authorized. A request-time DENY is reported at 403 by default (`capability_denied`), with the more specific codes listed in the verdict table and a single 401 carve-out (`unresolvable_grantee`); the positive verdict is ALLOW. — **Home:** core §5.2, §5.2a. ***Definition owed.***
*Not to be confused with:* Not an HTTP status by itself: a DENY is mapped to a status and code by the verdict-to-status table.

*See also:* [verdict](#verdict), [discriminator](#discriminator), [error code](#error-code)

<a id="deopt"></a>
### deopt

*Also:* deoptimization, fallback to the reference

*(EXTENSION-COMPUTE)* An engine falling back to interpreting the source IR instead of its own fast path. Allowed at production runtime as a safety net, but during an admission run it voids the evidence for that vector. — **Home:** COMPUTE §11.3; COMPUTE §11.4. ***Definition owed.***

*See also:* [alternate engine](#alternate-engine), [admission](#admission)

<a id="dependency"></a>
### dependency

*Also:* dependency registration, exact-match dependency, conservative static collection, completeness property

*(EXTENSION-COMPUTE)* In reactive mode: a tree path an installed subgraph reads through `compute/lookup/tree`. Every such path reachable in the expression graph, including behind untaken branches, is registered on its canonical absolute path, and only a write to exactly that path triggers re-evaluation. — **Home:** COMPUTE §7.1.
*Not to be confused with:* Not a package or build dependency.

*See also:* [subgraph](#subgraph), [install audit](#install-audit), [dependency index](#dependency-index)

<a id="dependency-contract"></a>
### dependency contract

*Also:* hard dependency

*(EXTENSION-REVISION)* The header block of an extension specification that says what installing it touches: what it depends on and who uses it, the namespaces, kinds and handler operations it owns, and the extension points it exposes and consumes, each derived from the document's own sections. — **Home:** REVISION header; SUBSCRIPTION header. ***Definition owed.***

*See also:* [extension](#extension)

<a id="dependency-index"></a>
### dependency index

*(EXTENSION-COMPUTE)* The peer-local runtime map from a tree path to the expressions and subgraphs that depend on it. It is not stored in the tree and is rebuilt on restart from the installed subgraphs. — **Home:** COMPUTE §7.1.

*See also:* [dependency](#dependency)

<a id="deployment"></a>
### deployment

*Also:* deployment configuration, deployed infrastructure, public deployment, node

1. *(EXTENSION-REGISTRY)* The set of peers run together under one choice of backends, trust anchors and name formats, often with a registry identity of its own; it may publish one signed service advertisement for the infrastructure its peers share. — **Home:** REGISTRY §1; REGISTRY §3b. ***Definition owed.***
   *Not to be confused with:* Not the act of deploying software.

2. *(EXTENSION-SIGNALING)* An operator-run instance of the signaling service. A public deployment is not an entity peer but a stateless service speaking its own small protocol; it chooses rate limits, TTL and which surfaces to offer. — **Home:** SIGNALING §9. ***Definition owed.***

*See also:* [distribution](#distribution), [operator](#operator), [data_relay](#datarelay), [backend](#backend), [unwrapped surface](#unwrapped-surface), [server role](#server-role)

<a id="deployment-topology"></a>
### deployment topology

*Also:* mixed-mode, namespace-scoped, single-trust-domain

*(EXTENSION-CONTENT)* How a system content handler instance divides access to the content store: namespace-scoped (the required default whenever it serves callers at different trust levels) or single-trust-domain (opt-in). Running one handler instance per namespace, each in its own topology, is conformant. — **Home:** CONTENT §6.4.1.

*See also:* [namespace-scoped topology](#namespace-scoped-topology), [single-trust-domain topology](#single-trust-domain-topology)

<a id="deposit"></a>
### deposit

*Also:* deposit order

*(EXTENSION-SIGNALING)* One blob placed at a key by offer. A bucket returns its deposits in deposit order, oldest first, and the validation gate counts offer deposits per side per establishment. — **Home:** SIGNALING §5. ***Definition owed.***

*See also:* [offer](#offer), [bucket](#bucket), [single-exchange completion](#single-exchange-completion)

<a id="depth"></a>
### depth

*Also:* max_delegation_depth, chain_depth, depth brake, evaluation depth, depth_exceeded, max_compute_depth

1. *(core)* Delegation depth allowed by a caveat: `max_delegation_depth` in a capability's delegation caveats caps how many further delegation hops may follow that capability. — **Home:** core §5.7.

2. *(EXTENSION-COMPUTE)* In COMPUTE: the budget counter for nested evaluation, decremented when an evaluation is entered and restored when it returns; tail calls do not consume it. Reaching zero gives `depth_exceeded`. — **Home:** COMPUTE §5.1; COMPUTE §4.1.
   *Not to be confused with:* Not delegation depth.

3. *(core)* A bounds counter inherited across a flow and incremented once per causal advancement; exceeding the peer's ceiling suspends the flow. This is the 'depth brake', kept distinct from TTL, which is a resource backstop. — **Home:** core §5.9, §3.11.
   *Not to be confused with:* Not the capability-chain limit: exceeding `chain_depth` suspends with `bounds_exceeded` (429), not `chain_depth_exceeded`.

*See also:* [bounds](#bounds), [delegation caveats](#delegation-caveats), [delegation chain depth](#delegation-chain-depth), [received nesting depth](#received-nesting-depth), [budget](#budget), [continuation](#continuation), [evaluation-limit codes](#evaluation-limit-codes)

<a id="dereference"></a>
### dereference

*Also:* dereferenceable

*(core)* To resolve an address to the thing it names: a content hash to the entity it identifies, or a path to what is bound there. The core defines an address as a value the protocol itself dispatches on or dereferences. — **Home:** core §1.2. ***Definition owed.***
*Not to be confused with:* Not pointer dereferencing in memory: what is resolved is a content hash or a tree path.

*See also:* [address](#address), [content hash](#content-hash), [path](#path), [type](#type), [universal dereferencing](#universal-dereferencing)

<a id="derive-to-meet"></a>
### derive-to-meet

*Also:* [derive-to-meet]

*(core)* A tag marking an entity whose content every consumer can recover and so derive for itself, which is why its format can be pinned at no cost. The core applies it to the `system/peer` identity entity, which is always authored under ECFv1-SHA-256. — **Home:** core §4.5a. ***Definition owed.***

*See also:* [home format](#home-format), [active content_hash_format](#active-contenthashformat)

<a id="derived-version"></a>
### derived version

*Also:* `derived: true`, writing version

*(EXTENSION-REVISION)* A version marked `derived: true`: the [sync merge](#sync-merge) of its parents, which are its cover. It writes nothing. Every other version is a **writing** version. A peer checks a derived version's root before going in to it, and computes its tree rather than fetching it. — **Home:** REVISION §2.1, §3.7.
*Not to be confused with:* Not a merge a person asks for, whose decisions are writes and which carries no mark.

<a id="derived-token-link"></a>
### derived-token link

*Also:* linkage entity, system/role/derived-token-link, derived-tokens/

*(EXTENSION-ROLE)* A bookkeeping entity per (peer, role, context) recording the content hash of the role-derived capability an assignment produced, so `unassign`, `re-derive` and the exclusion sweep can find it. It does not revoke anything. — **Home:** ROLE §2.4.

*See also:* [role-derived capability](#role-derived-capability), *re-derive*, [revocation marker](#revocation-marker)

<a id="detached-head"></a>
### detached HEAD

*Also:* detached mode

*(EXTENSION-REVISION)* The state after checking out a version rather than a branch: the head points at that version and no branch is active, so later commits are tracked by no branch. — **Home:** REVISION §8.3.

*See also:* [active branch](#active-branch), [checkout](#checkout), [head](#head)

<a id="detection-bound"></a>
### detection bound

*Also:* keepalive envelope, demotion envelope, consumer latency contract

*(EXTENSION-NETWORK)* The time within which a peer must demote an idle-dead counterpart, counted from the last answered exchange: suspect within (max_missed + 1) × interval_ms + max_missed × timeout_ms, and disconnected one timeout_ms later (150 s and 160 s at the defaults). Consumers may rely on it. — **Home:** NETWORK §5.4.1.

*See also:* [keepalive](#keepalive), [escalation](#escalation), [connected / suspect / disconnected](#connected-suspect-disconnected)

<a id="determinism"></a>
### determinism

*Also:* deterministic, cross-peer semantic determinism

*(EXTENSION-COMPUTE)* The compute requirement that pure operations give identical result hashes for identical input hashes on any peer at any time. Arithmetic, comparison, evaluation order and canonical encoding rules exist to make it hold. — **Home:** COMPUTE §8.1.

*See also:* [evaluation order](#evaluation-order), [pure](#pure), [builtin](#builtin)

<a id="deterministic"></a>
### deterministic

1. *(EXTENSION-REVISION)* *Retired in REVISION 4.0.* The former default `merge_order`. Where a merge orders entities it orders them by content hash, never by version hash and never by a setting. — **Home:** REVISION §2.2, §3.3.

2. *(EXTENSION-REVISION)* Between the edited entity and the deletion marker, whichever hash is lower byte-wise wins. Convergent but arbitrary. — **Home:** REVISION §2.3.

*See also:* [deterministic](#deterministic)

<a id="deterministic-signing"></a>
### deterministic signing

*(core)* Ed25519 signing per RFC 8032 §5.1.6, so one signer over one target always yields one signature. A verifier cannot detect non-compliance from one signature, and a second, different valid signature remains valid and the signer's own. — **Home:** core §7.3.

*See also:* [signature](#signature)

<a id="device"></a>
### device

*Also:* devices, the person's devices, own device, this device, multi-device

*(EXTENSION-IDENTITY)* The machine a person thinks of as theirs: *my laptop*, *my phone*. The identity extension uses it informally, as where keys are held: an agent is hot on each running device daemon, a quorum constituent may be held on a secondary device, and one machine may run several agents. No section says what a device groups, which peers, agents and grants, or how one is switched off as a unit. That belongs to a layer above the extensions, the administration of a person's peers, which is not yet designed. — **Home:** IDENTITY §2.3, §7.1, §11.5. ***Definition owed.***
*Not to be confused with:* Not a peer, an agent or a grantee. A device may hold several of each. Pitfalls: a device is a person's **reason** for a grant, never the mechanism, because a grant may go to any peer for any reason. A rule in core, an extension or a convention MUST NOT take *is this the person's device?* as a precondition, because nothing at those layers can check it, and an extension that records it (a discovery decision, a folder rule) has put it at the wrong layer. Switching a device off today is two operations: retire its agents' certificates (IDENTITY §9.5) and revoke the grants others issued to its peers. Not `system/device`, a peer's description of the machine it runs on.

*See also:* [agent](#agent), [peer](#peer), [grantee](#grantee)

<a id="diagnostic-notation"></a>
### diagnostic notation

*(CBOR)* The human-readable text form of CBOR defined by RFC 8949 §8, used for every example in the specifications. It is never what goes on the wire. — **Home:** CBOR §1.3, §8.

*See also:* [CBOR](#cbor)

<a id="dial-back"></a>
### dial-back

*Also:* check-reachability, network-dialback

*(EXTENSION-NETWORK)* A peer asks another to dial it back and learns from whether the dial arrived if it is publicly dialable. The asked peer dials only the address it observed on the request connection, never one named in the request, rate-limits per requester and keeps the payload small and fixed. — **Home:** NETWORK §6.7.2.
*Not to be confused with:* Not a callback to an address the requester chooses: that would make every dial-back peer a traffic reflector.

*See also:* [dial-back](#dial-back)

<a id="dialable"></a>
### dialable

*Also:* publicly dialable, undialable

*(EXTENSION-NETWORK)* Reachable by a dial to an address the peer publishes. A peer confirms it by dial-back before advertising the address. It is independent of whether the peer hosts its own tree, and a peer that is not dialable may still be reached by negotiation or through a connection it holds open. — **Home:** NETWORK §6.5.1a. ***Definition owed.***

*See also:* [dial-back](#dial-back), [listener](#listener), [advertisement](#advertisement)

<a id="dialer"></a>
### dialer

*Also:* dial, dialed, redial

*(core)* The end that opens a connection to a published address, and so becomes the initiator of the session. A dialer speaks only the binding the address names and never redials over a binding that is not secure; which end dialed confers no authority. — **Home:** core §4.0a, §4.1. ***Definition owed.***
*Not to be confused with:* Dialing is not a privilege: the session is symmetric once established, and either end may send an EXECUTE.

*See also:* [responder](#responder), [channel binding](#channel-binding), [discovery](#discovery)

<a id="diff"></a>
### diff

*Also:* revision/diff, diff baseline, system/tree:diff, diff change sets

1. *(EXTENSION-REVISION)* The revision operation that compares two versions' trie roots and returns the tree extension's diff of what changed between them, without applying anything. — **Home:** REVISION §4.4.14.

2. *(EXTENSION-TREE)* A deterministic comparison of two snapshots, `base` and `target`, listing added, removed and changed keys (sorted by key) and a count of unchanged ones. It is pure computation on the two snapshots and needs no tree access. — **Home:** TREE §4.

*See also:* [fetch-diff](#fetch-diff), [checkout](#checkout), [snapshot](#snapshot), [merge](#merge), [prefix-relative key](#prefix-relative-key), [target](#target)

<a id="digest"></a>
### digest

1. *(core)* The output of the hash function inside a content hash: the bytes that follow the leading format code. A full `system/hash` is the format code plus the digest; signatures and addresses use the full form, never the bare digest. — **Home:** core §1.2.
   *Not to be confused with:* Not the whole hash: a 'digest' here excludes the format code that every content hash begins with.

2. *(NTS)* The trailing component of a peer ID, after `key_type` and `hash_type`: for an identity-form peer ID it carries the public key itself, for a hashed form a hash of it. — **Home:** core §1.5, NTS §4.8. ***Definition owed.***

*See also:* [content hash](#content-hash), [format code](#format-code)

<a id="dimension"></a>
### dimension

*Also:* grant dimension, Dimension 1, Dimension 4

*(core)* One of the four independent axes a capability grant scopes and a permission check tests: handlers, operations, peers and resources. Handlers and resources are path-valued, operations and peers identifier-valued. — **Home:** core §3.6, §5.2. ***Definition owed.***
*Not to be confused with:* Not a dimension of a vector or a data cube: each is a separate include/exclude scope inside one grant.

*See also:* [grant](#grant), [scope](#scope), [path-scope](#path-scope), [id-scope](#id-scope)

<a id="direction"></a>
### direction

*(core)* One of the two one-way halves of a session's frame stream. Each end closes only its own direction, by sending the core's CLOSE message; a direction that ends without a received CLOSE was truncated. — **Home:** core §4.0. ***Definition owed.***

*See also:* [channel](#channel), [session](#session), [drain](#drain)

<a id="discovery"></a>
### discovery

*Also:* link-following, peer→transport discovery

1. *(EXTENSION-DISCOVERY)* The discovery extension's job: finding peers one does not already know, and putting each to the user for an explicit decision. It finds and prompts; it never connects or grants by itself. — **Home:** DISCOVERY §1.
   *Not to be confused with:* Not name lookup (given a name, find the peer), which is the registry extension's job.

2. *(EXTENSION-NETWORK)* How a consumer that holds only a peer id learns where that peer can be reached. The network extension defines no lookup service; it defines the transport set, which any party may hand over and the consumer verifies. — **Home:** NETWORK §6.5.4. ***Definition owed.***
   *Not to be confused with:* Not local-network peer discovery (mDNS / DNS-SD), which is a separate extension.

*See also:* [floor](#floor), [invariant pointer](#invariant-pointer), [initial capability](#initial-capability), [discovery dial](#discovery-dial), [discovery locality](#discovery-locality), [discovery floor](#discovery-floor), [candidate](#candidate), [grant-prompt flow](#grant-prompt-flow), [transport set](#transport-set), [transport profile](#transport-profile)

<a id="discovery-dial"></a>
### discovery dial

*(core)* A dial made by address alone, which authenticates whatever key answers rather than one the caller chose. An implementation never makes one implicitly and sends nothing until its caller accepts the received peer ID (trust on first use). — **Home:** core §4.7.

*See also:* [discovery](#discovery)

<a id="discovery-floor"></a>
### discovery floor

*Also:* SHOULD floor, capability floor

*(core)* The minimum scope a peer grants any authenticated peer so it can find out what it serves — read `system/type/*` and `system/handler/*`, invoke `system/capability:request`. — **Home:** core §4.4, §6.9a.0. ***Definition owed.***

*See also:* [discovery](#discovery), [floor](#floor), [initial capability](#initial-capability), [policy entry](#policy-entry)

<a id="discovery-locality"></a>
### discovery locality

*(core)* An entity that core machinery must discover (not merely fetch by a hash it already holds) must be findable either by recorded discovery or by a path constructable without extension knowledge, never by a path built from an extension-private scheme. — **Home:** core §3.5.

*See also:* [discovery](#discovery)

<a id="discovery-signal"></a>
### discovery signal

*(EXTENSION-NETWORK)* How a consumer learns that a peer offers an optional section — by the response of that section's operation, never by whether its types are registered. — **Home:** NETWORK §12.3.

*See also:* [discovery](#discovery)

<a id="discriminating-vector"></a>
### discriminating vector

*Also:* discriminating input, discriminating arm, discriminating control

*(core)* A conformance input chosen so that a conformant implementation and a plausible non-conformant one give different results; without it a check set cannot fail the wrong reading. Example: a map whose keys sort differently under length-first and bytewise ordering. — **Home:** core §1.3, CBOR Appendix E.1. ***Definition owed.***

*See also:* [vector](#vector), [conformance](#conformance)

<a id="discriminator"></a>
### discriminator

*(core)* The test that picks which authority a handler-level check runs against — whether the access serves a live caller's request, never who derived the path or who initiated the chain. — **Home:** core §6.8.

*See also:* [discriminator](#discriminator)

<a id="dispatch"></a>
### dispatch

*Also:* remote dispatch, dispatch surface, dispatcher

1. *(core)* Delivering a request to the handler that serves its path: the target path is canonicalized, the handler is found by walking the tree backward from that path to the longest prefix holding a `system/handler` entity, and the request is checked and handed to it. The same rules apply whether the request came over the wire, from another handler in the same peer (sub-dispatch), or is sent to another peer (remote dispatch). — **Home:** core §6.6, §6.5.
   *Not to be confused with:* Not a message queue or worker pool: a handler is found by its position in the tree, and the tree is the source of truth.

2. *(core)* A stored capability that authorizes a future dispatch made on someone's behalf, such as a continuation's advance; it is checked each time it is used, and may be minted by one peer and wielded by another. — **Home:** core §5.2, §5.5a. ***Definition owed.***

3. *(core)* The function that turns a request URI into the absolute path dispatch walks — strip `entity://`, prepend `/`, qualify a peer-relative path with the local peer ID, and refuse an invalid result. — **Home:** core §1.4.

*See also:* [handler](#handler), [continuation](#continuation), [entity-native handler](#entity-native-handler), [sub-dispatch](#sub-dispatch), [dispatch chain](#dispatch-chain), [dispatch authority](#dispatch-authority), [dispatch index](#dispatch-index), [dispatch uniformity](#dispatch-uniformity)

<a id="dispatch-authority"></a>
### dispatch authority

*Also:* SELF / GRANT / ABSENT, SELF, GRANT, ABSENT

*(core)* The authority a permission check runs against at a dispatch. It has three states that must stay distinct: SELF (wire entry; the caller's capability), GRANT (an in-process sub-dispatch; the executing handler's grant), and ABSENT (no grant and no capability supplied), which must deny. — **Home:** core §5.2.
*Not to be confused with:* Not an optional value: modelling it as 'capability or none' merges SELF and ABSENT.

*See also:* [dispatch](#dispatch)

<a id="dispatch-boundary"></a>
### dispatch boundary

*(EXTENSION-COMPUTE)* Where an entity-native handler's evaluation result is turned into the response entity (a `compute/result` is unwrapped, a `compute/error` is returned at status 200, a bare primitive is wrapped). — **Home:** COMPUTE §3.2. ***Definition owed.***

*See also:* [boundary](#boundary)

<a id="dispatch-chain"></a>
### dispatch chain

*(core)* The fixed order of steps every received request goes through before its handler runs: decode and bound the frame, canonicalize the path and refuse an invalid or foreign one, verify integrity and the request, resolve the handler, check permission, and validate the handler's grant. The handler is resolved before permission is checked, so an unregistered path answers 404 rather than 403. — **Home:** core §6.5. ***Definition owed.***

*See also:* [chain](#chain), [dispatch](#dispatch)

<a id="dispatch-index"></a>
### dispatch index

*(core)* An optional in-memory cache of handler locations derived from the tree; it must give the same results as the tree walk. — **Home:** core §6.1, §6.6.

*See also:* [dispatch](#dispatch)

<a id="dispatch-ladder"></a>
### dispatch ladder

*Also:* §10 ladder, rung, outbound dispatch ladder, most-live

*(EXTENSION-NETWORK)* The order in which outbound dispatch tries to reach a remote peer: reuse a live connection; otherwise sign with a held capability where one exists and dial the target's transport profiles by reachability class; then traversal through the live-establishment seam; then store-and-forward through the dispatch-fallback seam; then the outbound queue or an unreachable error. — **Home:** NETWORK §10. ***Definition owed.***

*See also:* [dispatch](#dispatch), [address resolution](#address-resolution), [live-establishment seam](#live-establishment-seam), [dispatch-fallback seam](#dispatch-fallback-seam), [held](#held), [outbound dispatch](#outbound-dispatch)

<a id="dispatch-mode"></a>
### dispatch mode

*Also:* pass-through, inject, trigger, merge, final_params

*(EXTENSION-CONTINUATION)* How a continuation builds the params of its dispatch from its stored `params` and the incoming result, chosen by which fields are present: pass-through (the result is the params), inject (the result is placed at `result_field`), trigger (the result is ignored) or merge (a map result is shallow-merged over the params). — **Home:** CONTINUATION §2.1.

*See also:* [forward continuation](#forward-continuation), [params](#params), [trigger](#trigger), [transform](#transform)

<a id="dispatch-uniformity"></a>
### dispatch uniformity

*(core)* Dispatch treats every handler the same whatever backs it — compiled code, a runtime-registered callable, or an entity-native expression — and a handler's result is identical on every dispatch surface (wire, in-process, remote). — **Home:** core §6.6, §3.3.

*See also:* [dispatch](#dispatch)

<a id="dispatch-fallback-seam"></a>
### dispatch-fallback seam

*Also:* dispatch_fallback, store-and-forward escalation

*(EXTENSION-NETWORK)* The slot in outbound dispatch where an installed store-and-forward extension can deliver to a peer with no live path. It is consulted once, after traversal and before the queue-or-error terminal, at the point that holds both the destination and the request; with nothing registered it returns null and dispatch is unchanged. — **Home:** NETWORK §10.2.

*See also:* [live-establishment seam](#live-establishment-seam), [dispatch ladder](#dispatch-ladder), [additive, no-regression property](#additive-no-regression-property)

<a id="display"></a>
### display

*(EXTENSION-REVISION)* What an open [frontier](#frontier) shows: the entity bound at the path, any kept copies beside it, and the [conflict record](#conflict-record). It is computed and is never a write: what a peer shows is never read as a decision. A display that ended is unbound where the live tree still holds it. — **Home:** REVISION §2.2.

<a id="dissemination-tree"></a>
### dissemination tree

*Also:* intermediate peer, upstream peer, downstream subscriber

*(EXTENSION-SUBSCRIPTION)* The tree of peers that forms when a peer at capacity redirects new subscribers to peers already subscribed to the same prefix; each intermediate peer writes what it receives into its own tree, which fires its own downstream subscribers. Informative; depth grows with the logarithm of the number of subscribers. — **Home:** SUBSCRIPTION §8.
*Not to be confused with:* Not the entity tree: a tree of peers relaying a prefix's changes.

*See also:* [bounded fan-out](#bounded-fan-out), [redirect](#redirect), [K](#k)

<a id="dissolve"></a>
### dissolve

*Also:* dissolution, dissolved

*(EXTENSION-GROUP)* The group lifecycle operation, signed by the group's quorum, that ends a group: it revokes the member entries and every live agent certificate of the group's agents, and archives (does not delete) the group entity. It ends no capability a third party holds. — **Home:** GROUP §6.5.
*Not to be confused with:* Not deletion of the group's data, and not revocation of capabilities its agents issued: those end only by revocation marker or expiry.

*See also:* [merge](#merge), [split](#split), [revoke](#revoke), [form](#form)

<a id="distribution"></a>
### distribution

*Also:* distributor, shipped resolver-config

*(EXTENSION-REGISTRY)* The party that packages and ships a peer build together with its preconfigured resolver-config, pinned registry peer-ids and pre-cached bindings; users inherit these by accepting the build. Some rules bind what a distribution may ship while leaving the operator free to configure otherwise. — **Home:** REGISTRY §7.1; REGISTRY §4.1. ***Definition owed.***
*Not to be confused with:* Not the operator: a distribution chooses defaults it ships to others; an operator chooses for its own peer.

*See also:* [bootstrap-with-precedes](#bootstrap-with-precedes), [operator](#operator), [acknowledge_name_disclosure](#acknowledgenamedisclosure), [deployment](#deployment)

<a id="divergence"></a>
### divergence

*Also:* diverged, divergence point

*(EXTENSION-REVISION)* Two versions have diverged when neither is at or behind the other, read by its [cover](#cover); going in is then the sync merge, and push refuses to send. — **Home:** REVISION §3.4.

*See also:* [merge](#merge), [fast-forward](#fast-forward), [common ancestor](#common-ancestor), [divergence point](#divergence-point)

<a id="divergence-point"></a>
### divergence point

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* A term of the pairwise trie merge, which is gone. — **Home:** REVISION §5.5.

*See also:* [divergence](#divergence)

<a id="domain-handler"></a>
### domain handler

*Also:* domain entities

*(core)* A handler registered at a path outside `system/` that implements operations of an application domain (files, messages and the like), as opposed to a system handler. Its placement follows the domain it belongs to. — **Home:** core §6.4.

*See also:* [handler](#handler), [system handler](#system-handler), [envelope](#envelope)

<a id="domain-refusal"></a>
### domain refusal

*Also:* domain 404

*(EXTENSION-HISTORY)* A refusal from a handler that exists and ran, because of the operation's own subject — for history rollback, the restore point is not in the path's history — as opposed to a refusal raised at dispatch before the handler runs. Its code is the extension's to define. — **Home:** HISTORY Appendix A.
*Not to be confused with:* Not the 404 default (no such handler): a domain 404 means the handler answered.

*See also:* [error code](#error-code), [refusal](#refusal), [rollback](#rollback)

<a id="domain-tagged-input"></a>
### domain-tagged input

*Also:* domain-tagged signing input, tagged input

*(core)* A byte string a specification defines for signing that begins with an ASCII tag, so it can never be mistaken for a content hash. Apart from content hashes of entities it has decided to sign, these are the only things a peer's identity key signs. — **Home:** core §7.3.
*Not to be confused with:* Domain separation between entities themselves is by their type, which is inside the hashed bytes; the tag is only for inputs that are not entities.

*See also:* [signature](#signature), [content hash](#content-hash), [format code](#format-code)

<a id="dotted-path"></a>
### dotted path

*(EXTENSION-CONTINUATION)* A field path written with dots, such as `data.metrics.score`, navigated through the maps of a value inside a continuation transform. If a segment is missing the result is null. — **Home:** CONTINUATION §2.2. ***Definition owed.***
*Not to be confused with:* Not a tree path: it navigates fields inside a value, not entities in the tree.

*See also:* [extract](#extract), [select](#select), [transform](#transform)

<a id="drain"></a>
### drain

*Also:* draining, drains, drain_pending, pending delivery

1. *(core)* `draining` as a reported state: the last phase of a peer's own runtime status (starting, ready, draining), meaning responses are limited or not expected; also a value of a connection's `status`. — **Home:** core §3.13. ***Definition owed.***

2. *(EXTENSION-NETWORK)* Of pending deliveries: on reconnection, sending the messages queued for a peer in sequence order, discarding expired ones and stopping if the connection fails again. — **Home:** NETWORK §8.3.

*See also:* [direction](#direction), [session](#session), [pending delivery](#pending-delivery)

<a id="drivable"></a>
### drivable

*Also:* driven, not drivable

*(core)* Said of a conformance requirement that a test client can exercise over the wire against a running peer. A requirement that cannot be driven (an internal failure, say) is checked by other means, such as a source audit. — **Home:** core §3.3, §9. ***Definition owed.***

*See also:* [conformance](#conformance), [vector](#vector), [discriminating vector](#discriminating-vector)

<a id="drive"></a>
### drive

*(EXTENSION-SUBSCRIPTION)* The workload a conformance property is stated over. For convergent mirroring: N external writes at one peer of a mirror topology, each matching a subscription whose delivery reaches the mirroring peer. — **Home:** SUBSCRIPTION §6.3.

*See also:* [drivable](#drivable), [convergent mirroring](#convergent-mirroring)

<a id="dual-capability-check"></a>
### dual capability check

*Also:* dual capability model, history handler capability, target path capability

*(EXTENSION-HISTORY)* Every history operation needs two authorizations: a grant to use the history handler for that operation, and the caller's capability (bounded by the handler's serve bound) covering the target path — get for query, put for rollback — so history cannot reveal or change what the caller otherwise could not. — **Home:** HISTORY §4.2.

*See also:* [serve bound](#serve-bound), [query](#query), [rollback](#rollback)

<a id="dual-reference"></a>
### dual reference

*(EXTENSION-QUERY)* A link that carries both a tree path and a content hash: the path for navigation, the hash for verifying the referent. Recommended for cross-peer and verified links. — **Home:** QUERY §11.2.

*See also:* [hash reference](#hash-reference), [path link index](#path-link-index)

<a id="dual-check"></a>
### dual-check

*Also:* full-resolution dual-check, handler-grant ceiling

*(EXTENSION-COMPUTE)* When a handler-mode `compute/apply` carries its own capability, the dispatch uses it, but `ctx.capability` must also cover the target handler, operation and resource. The check can only narrow what the evaluation could already do. — **Home:** COMPUTE §2.1 (compute/apply).

*See also:* [`ctx.capability`](#ctx-capability), [handler mode](#handler-mode), [compute/apply](#compute-apply)

<a id="dual-form-lookup"></a>
### dual-form lookup

*Also:* dual-form discipline, hex form, Base58 form, first-contact canonicalization

*(core)* How a peer finds the policy entry for a connecting identity: first under the hex of the identity's `system/peer` content hash, then under its Base58 peer ID, then the `default` entry. When the Base58 form matches, the peer should rewrite it in hex form (first-contact canonicalization). — **Home:** core §6.9a.1.

*See also:* [policy entry](#policy-entry), [seed capability](#seed-capability)

<a id="dual-sig"></a>
### dual-sig

*Also:* dual signature, missing_dual_sig

*(EXTENSION-IDENTITY)* The signature topology of an identity-rotation-handoff: both the old key (its attesting, which must hold the target cert's function) and the new key (its attested) sign it. — **Home:** IDENTITY §4.3.

*See also:* [identity-rotation-handoff](#identity-rotation-handoff), [K-of-N node](#k-of-n-node)

<a id="dual-subtree-sync-surface"></a>
### dual-subtree sync surface

*Also:* sync surface, contact-facing sync surface, two-tier sync, dual-subtree

*(EXTENSION-IDENTITY)* The two subtrees an identity exposes to contacts: its system/identity/public/ subtree and its quorum's system/quorum/{trusts_quorum}/ subtree. Contacts subscribe to both; internal certs, contacts entries and peer-config are not exposed. — **Home:** IDENTITY §5.2.

*See also:* [audience](#audience), [contact](#contact), [quorum-publish](#quorum-publish)

<a id="duplex-taxonomy"></a>
### duplex taxonomy

*Also:* full-duplex, half-duplex, one-way fetch, full-duplex transport

*(EXTENSION-NETWORK)* The classification of transports by whether one connection carries requests both ways: full-duplex (tcp, websocket, webrtc, quic) — one connection reused both ways; half-duplex (http) — only the dialing side sends, so two-way dispatch needs a listener on each side; one-way fetch (http-poll) — no session at all. — **Home:** NETWORK §6.5.1b.

*See also:* [listener](#listener), [http-poll](#http-poll), [keepalive](#keepalive)

<a id="e-section"></a>
## E

<a id="ecf-entity-canonical-form"></a>
### ECF (Entity Canonical Form)

*Also:* canonical encoding, canonical ECF, deterministic encoding, non-canonical ECF

*(CBOR)* The one deterministic CBOR encoding every entity is hashed and signed in, so identical data always gives identical bytes and the same content hash. It follows RFC 8949 §4.2 but sorts map keys length-first (§4.2.3), never bytewise (§4.2.1), and also requires minimal integers, definite lengths, shortest floats and no duplicate keys. — **Home:** core §1.3; CBOR §4.
*Not to be confused with:* Not RFC 8949's 'core deterministic encoding': that orders keys bytewise, which this protocol does not use.

*See also:* [content hash](#content-hash), [diagnostic notation](#diagnostic-notation), [ECF-CDDL](#ecf-cddl), [ECFv1-SHA-256](#ecfv1-sha-256)

<a id="ecf-cddl"></a>
### ECF-CDDL

*(CBOR)* The canonical CDDL text form used for type definitions stored in `system/type` entities, fixed so that a type definition always has the same content hash. — **Home:** CBOR §7.5.

*See also:* [type definition](#type-definition)

<a id="ecfv1-sha-256"></a>
### ECFv1-SHA-256

*Also:* 0x00, ecfv1-sha256, floor format

*(core)* ECF encoding hashed with SHA-256: a 32-byte digest, 33 bytes with its leading format code. The width is this format's, not `system/hash`'s: a reference's length follows its format byte. It is the production format, the floor every peer supports, and the default home format; its text name is `ecfv1-sha256`. — **Home:** core §1.2, §1.2a, §8.2.

*See also:* [ECFv1-SHA-256](#ecfv1-sha-256)

<a id="effective"></a>
### effective

*(core)* The set of paths a request actually names in its `resource` — its targets after the caller's own exclusions. The dispatch-level check and the handler must both take their subject from this one function, and a handler must not act outside it or widen it. — **Home:** core §5.2.

*See also:* [effective](#effective)

<a id="effective-definition"></a>
### effective definition

*(NTS)* The complete field set of a type once everything it inherits through `extends` has been merged in; validation and compatibility are judged against it. — **Home:** NTS §6.1.

*See also:* [effective](#effective)

<a id="effective-grant-scope"></a>
### effective grant scope

*(core)* A grant dimension's includes minus its excludes; a request's effective targets must fall within it. — **Home:** core §5.2, §9.1. ***Definition owed.***

*See also:* [effective](#effective)

<a id="effective-grants"></a>
### effective grants

*(EXTENSION-TREE)* What a view tree lets a handler reach for one request: a path is in it when both the request capability and the handler's serve bound allow it. It is an intersection of verdicts, not a constructed grant set. — **Home:** TREE §8.1.

*See also:* [view tree](#view-tree), [serve bound](#serve-bound), [verdict](#verdict), [effective grant scope](#effective-grant-scope)

<a id="eligibility"></a>
### eligibility

*Also:* eligible_kinds, name_format_dispatch, name-transmitting, name transmission, kind-scoped

*(EXTENSION-REGISTRY)* The set of backend kinds a resolver may consult for a given name: the union of the kinds named by every `name_format_dispatch` rule whose pattern matches it, all kinds if there are no rules, and none if rules exist but none match. It depends on the name alone; order between eligible backends comes from chain priority. — **Home:** REGISTRY §4.1.
*Not to be confused with:* Not a routing table: rules carry no precedence and evaluation does not stop at the first match.

*See also:* [name matcher](#name-matcher), [broad pattern](#broad-pattern), [catch-all](#catch-all), [meta-resolver](#meta-resolver), [bare](#bare)

<a id="embedded"></a>
### embedded

*Also:* mode=embedded, embedded cert, embedded_attestation

*(EXTENSION-IDENTITY)* The publication mode in which an agent cert has no tree path and travels inside the capability it is embedded in, readable by that capability's holders; create_attestation does not bind it and returns a zero attestation_hash. publish_attestation cannot move it. — **Home:** IDENTITY §4.2a; §5.1. ***Definition owed.***
*Not to be confused with:* Not core's embedded peer (a peer hosting its key-holder in the same process).

*See also:* [mode](#mode), [canonical storage path](#canonical-storage-path), [agent](#agent)

<a id="embedded-peer"></a>
### embedded peer

*Also:* in-process peer

*(core)* A peer that hosts its key-holder in the same process and accepts no inbound authenticate (a web frontend, a CLI owning its namespace). It still materializes its owner capability at start-up. — **Home:** core §6.9a.0.

*See also:* [bootstrap](#bootstrap)

<a id="emission-context"></a>
### emission context

*Also:* emission_context

1. *(EXTENSION-COMPUTE)* The context of the tree write that triggered a reactive re-evaluation, from which the cascade depth is read and the `chain_id` inherited. — **Home:** COMPUTE §7.2; COMPUTE §7.4. ***Definition owed.***

2. *(EXTENSION-SUBSCRIPTION)* The bounds of the tree write that triggered a change, passed to subscription matching. A notification inherits its chain_id and cascade_depth from it, but gets a fresh budget, ttl and visited list. — **Home:** SUBSCRIPTION §4.1, §4.5.

*See also:* [cascade](#cascade), [chain](#chain), [emit pathway](#emit-pathway), [bounds](#bounds), [independent budget](#independent-budget), [execution context](#execution-context)

<a id="emit"></a>
### emit

*Also:* emitting

*(core)* For a code in an address (a hash format, a key type, a peer ID): to mint or transmit a value under that code. A peer must not emit a reserved code. — **Home:** core §1.2.

*See also:* [format code](#format-code), [reserved](#reserved), [experimental range](#experimental-range), [emit pathway](#emit-pathway)

<a id="emit-cascade"></a>
### emit cascade

*(EXTENSION-REVISION)* The follow-on processing a tree write sets off as consumers on the emit pathway react to it. A consumer that fails can halt the rest of it (see cascade halt). — **Home:** REVISION §6.1. ***Definition owed.***

*See also:* [cascade](#cascade), [cascade halt](#cascade-halt), [emit pathway](#emit-pathway)

<a id="emit-pathway"></a>
### emit pathway

*(core)* The mechanism by which a tree write's events (a content-store event when a new entity is stored, a tree-change event when a binding changes) reach extension consumers. It must be live even with no consumer. — **Home:** core §6.10, §6.13(c).
*Not to be confused with:* Not a general publish/subscribe bus: it carries only the store and bind events of tree writes.

*See also:* [emit](#emit), [tree-change event](#tree-change-event), [content-store event](#content-store-event), [emit cascade](#emit-cascade)

<a id="empty-params-shape"></a>
### empty-params shape

*(core)* What an EXECUTE carries in its required `params` when an operation takes no parameters: a `primitive/any` entity whose data is the canonical CBOR empty map (the single byte `a0`), so its content hash is the same everywhere. — **Home:** core §3.2.

*See also:* [params](#params), [EXECUTE](#execute)

<a id="emptyquery"></a>
### empty_query

*Also:* empty_query gate

*(EXTENSION-QUERY)* The refusal (400) of a query expression with no filter field present at all, since it would match every entity. A filter present with an empty value, such as `path_prefix: ""`, does not trigger it. — **Home:** QUERY §5.4.

*See also:* [query expression](#query-expression)

<a id="encodeequal-decodereject"></a>
### encode_equal / decode_reject

*Also:* encode_equal, decode_reject

*(CBOR)* The two kinds of ECF conformance vector. An `encode_equal` vector gives an input and the exact canonical bytes an encoder must produce; a `decode_reject` vector gives wire bytes a decoder must refuse. — **Home:** CBOR Appendix E.2.

*See also:* [vector](#vector), [fixture](#fixture)

<a id="encountered-during-read"></a>
### encountered-during-read

*Also:* minimum resolution guarantee

*(EXTENSION-COMPUTE)* The least hash resolution every implementation must support without `content_store_access`: a hash seen in a `system/hash`-typed field during an earlier tree read in the same evaluation, and naming a compute-typed entity, stays resolvable for the rest of that evaluation. — **Home:** COMPUTE §4.2.

*See also:* [content store access model](#content-store-access-model)

<a id="end"></a>
### end

*Also:* accepting end, core-only end, either end, every end

*(EXTENSION-NETWORK)* Either party holding one side of a connection, whether or not it implements this extension; the accepting end is the side that accepted rather than dialed, and a core-only end implements only the core and answers a ping with 501. Keepalive answering is owed by every end, not by a role. — **Home:** NETWORK §5.0. ***Definition owed.***
*Not to be confused with:* Not the same as a peer: a client that only dials and serves no handlers is still an end and still answers pings.

*See also:* [initiator / responder](#initiator-responder), [client-style initiator](#client-style-initiator), [keepalive](#keepalive)

<a id="ended"></a>
### ended

*Also:* identity_is_ended, target_ended

*(EXTENSION-IDENTITY)* Said of a cert where the reader applies a recovery or retirement of it: it no longer holds its function in any walk that confers authority, and every handoff descending from it ends with it. A recovery keeps the function it inherits from its ended target. — **Home:** IDENTITY §3.6.
*Not to be confused with:* Not revoked or expired: ending is per reader, by an applied lifecycle event; an ended controller's key stays confined.

*See also:* [identity-retirement](#identity-retirement), [identity-rotation-recovery](#identity-rotation-recovery), [live](#live), [controller confinement](#controller-confinement)

<a id="endpoint"></a>
### endpoint

*Also:* system/substitute/endpoint, endpoint_hint, tree_url_prefix, content_url_prefix, tree_leaf_suffix, two-prefix model, publisher commitment, endpoint-less profile

1. *(EXTENSION-DISCOVERY)* `endpoint_hint` in a discovery candidate: an opaque hint of where the observed peer can be reached, such as a LAN address and port; for the rendezvous backend it identifies the specific deposit. — **Home:** DISCOVERY §2.1. ***Definition owed.***

2. *(EXTENSION-NETWORK)* In a transport profile, where the peer is reached: for a live profile (tcp, websocket, http) a single scheme-prefixed url; an http-poll profile carries URL prefixes instead; a webrtc profile carries none, because its channel is negotiated, not dialed. — **Home:** NETWORK §6.5.1a.

3. *(EXTENSION-REGISTRY)* In a service advertisement, a string carrying a URI in the form the service uses (`stun:`, `turn:`, or a carrier URL such as `wss://`), published and used byte for byte. It is not a transport-profile endpoint object. — **Home:** REGISTRY §3b.0.
   *Not to be confused with:* Not a peer's network address object: a reflector or relay is not a peer and has no identity.

4. *(EXTENSION-SUBSTITUTE)* In a substitute source: the opaque, per-`substitute_type` description of where to fetch from, interpreted by that type's convention handler. For the HTTP convention it is a `system/substitute/endpoint` giving a tree URL prefix and a required, separate content URL prefix, a content layout and a tree-leaf suffix. — **Home:** SUBSTITUTE §2.1.

*See also:* [content_layout](#contentlayout), [substitute source](#substitute-source), [candidate](#candidate), [transport profile](#transport-profile), [address](#address), [advertisement](#advertisement), [data_relay](#datarelay), [inbox_relay](#inboxrelay), [deployment](#deployment)

<a id="entitled-signers"></a>
### entitled signers

*Also:* entitled signer, entitled_signers, entitled set

*(EXTENSION-IDENTITY)* The signers a statement's type requires, and so the only signatures a keeper keeps for it: a quorum's current set for a top-level cert, retirement or recovery; the attesting key for a single-sig cert; both keys of a handoff; and for a recovery also the cached publish's signers and its attested key. — **Home:** IDENTITY §6.2.

*See also:* [keep](#keep), [arrival](#arrival), [dual-sig](#dual-sig), [current signer set](#current-signer-set)

<a id="entity"></a>
### entity

*Also:* entities

1. *(core)* The protocol's unit of data: a typed payload `{type, data}` carrying its `content_hash`, which is computed from the type and data. An entity is immutable and identified by its content; a mutable location is a path in the tree that is bound to an entity's hash. — **Home:** core §1.1.
   *Not to be confused with:* Not a database row or ORM object with a stable id that is updated in place: changing the data makes a different entity with a different hash.

2. *(NTS)* The abstract structural root that every type specializes. Its materialized form with a hash, used as a field's type, is `core/entity`. — **Home:** NTS §2.7.1.

*See also:* [content hash](#content-hash), [type](#type), [tree](#tree), [content store](#content-store), [envelope](#envelope), [path](#path), [core/entity](#core-entity), [entity tree](#entity-tree), [entity reference](#entity-reference), [entity fidelity](#entity-fidelity)

<a id="entity-envelope"></a>
### entity envelope

*(NTS)* A field slot typed `core/entity`, holding a complete entity `{type, data, content_hash}` rather than a bare value. — **Home:** NTS §2.8.

*See also:* [envelope](#envelope), [core/entity](#core-entity)

<a id="entity-fidelity"></a>
### entity fidelity

*(core)* The obligation to keep entities exact everywhere — validate each received entity's hash, resolve an entity used for authority only through an address verified against its content, and preserve every field, including unknown ones. — **Home:** core §1.8; CBOR §5.4.

*See also:* [entity](#entity)

<a id="entity-reference"></a>
### entity reference

*(core)* One entity names another by putting its content hash (a `system/hash`) in a data field. — **Home:** core §1.1.
*Not to be confused with:* Not a pointer or foreign key that can be updated: it names fixed content.

*See also:* [entity](#entity)

<a id="entity-tree"></a>
### entity tree

*Also:* location index

*(core)* A peer's mutable namespace of paths, each bound to the content hash of an entity held in the immutable content store. It is a flat path-to-hash mapping, not a filesystem; a path can be bound and also be a prefix of other paths. — **Home:** core §1.7.
*Not to be confused with:* Not a filesystem or a git tree object, and not a path-to-entity map: a path binds a hash, and the entities live in a separate deduplicated store.

*See also:* [entity](#entity), [tree](#tree), [content store](#content-store)

<a id="entity-uri"></a>
### entity URI

*(core)* An address of the form `entity://<peer_id>/<path>`. Its authority component is a peer ID, never a host name; one that is not a peer ID makes the string not a URI. — **Home:** core §1.4.
*Not to be confused with:* The authority is not host[:port]: it names a peer by its identity.

*See also:* [entity](#entity)

<a id="entity-native-handler"></a>
### entity-native handler

*Also:* expression_path, language-native, compiled handler

*(core)* A handler whose body is an entity in the tree, named by its `expression_path`, rather than code compiled into the peer. Dispatch evaluates the expression with the handler's grant as its authority; dispatch treats it exactly as it treats a compiled handler. — **Home:** core §6.1.
*Not to be confused with:* Not a script plug-in with its own privileges: it runs under the handler's grant, like any other handler.

*See also:* [handler](#handler), [dispatch](#dispatch), [compute](#compute), [evaluation scope](#evaluation-scope), [dispatch uniformity](#dispatch-uniformity)

<a id="enumeration"></a>
### enumeration

*Also:* registry browse, browse

*(EXTENSION-REGISTRY)* Finding out which names a registry carries. The authenticated way is to walk the registry's published trie from its signed root, which fails visibly if a node is withheld; a served listing is a convenience and must not be presented as the registry's contents. — **Home:** REGISTRY §6a.3a.

*See also:* [by-name pointer](#by-name-pointer), [binding-manifest](#binding-manifest), [fourth actor](#fourth-actor)

<a id="envelope"></a>
### envelope

*Also:* core/envelope, frame envelope, included, root, system/protocol/envelope

1. *(core)* A `root` entity plus an `included` map of supporting entities keyed by their content hashes. The root's type decides what the frame is; the wire wrapper is closed and holds nothing else. — **Home:** core §3.1.
   *Not to be confused with:* Not an encryption envelope or a mail-style header wrapper: it is a root entity plus a pool of entities addressed by hash.

2. *(core)* The bundle a wire frame carries: a map holding a `root` entity and, when it has entries, an `included` map of supporting entities keyed by their content hashes, and nothing else. A request is its envelope, not just its root. — **Home:** core §3.1, §3.3; CBOR §5.3.

*See also:* [included](#included), [frame](#frame)

<a id="envelope-name"></a>
### envelope name

*Also:* name of an envelope

*(CBOR)* SHA-256 over the ECF encoding of one array: the root's content hash, then every `included` key in the envelope's canonical order. A request is identified by the name of its envelope, and a response carries that name as `request`. — **Home:** CBOR §5.3; core §3.3.
*Not to be confused with:* 'Name' here is a digest, not a human-readable label.

*See also:* [envelope](#envelope), [request](#request), [demultiplex](#demultiplex)

<a id="envelope-opacity"></a>
### envelope opacity

*(EXTENSION-RELAY)* The rule that a relay holds the inner envelope it carries as opaque bytes: it never decodes, inspects, re-encodes or alters it while forwarding, storing or delivering it, and routes only on the relay envelope's outer fields. — **Home:** RELAY §9.
*Not to be confused with:* Not encryption: opacity is a rule the relay obeys; hiding the content from the relay is the job of encryption.

*See also:* [inner envelope](#inner-envelope), [relay envelope](#relay-envelope)

<a id="ephemeral"></a>
### ephemeral

1. *(EXTENSION-TREE)* Of a non-default tree: not persisted across restarts. Set by the `ephemeral` flag of its config; the default is false. — **Home:** TREE §7.1. ***Definition owed.***

2. *(EXTENSION-TREE)* Of a view tree: existing for one request, created at dispatch and destroyed when the request completes, unless cached for reuse. — **Home:** TREE §8.8.

*See also:* [non-default tree](#non-default-tree), [view tree](#view-tree)

<a id="error-code"></a>
### error code

*Also:* code, error codes

*(NTS)* The machine-readable `code` string in a refusal's result, carried beside the numeric status. Codes are scoped per handler or component; for many refusals the core fixes which code and status a peer must return. — **Home:** core §3.3, §6.12; NTS §9.6.

*See also:* [status](#status), [DENY](#deny), [discriminator](#discriminator)

<a id="error-as-value"></a>
### error-as-value

*Also:* error value

*(EXTENSION-COMPUTE)* A failure during evaluation produces a `compute/error` value that flows on through computation, like NaN in IEEE 754, and is returned at status 200. A 4xx status is kept for refusing the request itself before evaluation. — **Home:** COMPUTE §7.2; COMPUTE §3.2.
*Not to be confused with:* Not an exception: evaluation completes and its result is the error.

*See also:* [compute/error](#compute-error), [short-circuit](#short-circuit), [consumed position](#consumed-position), [contained position](#contained-position), [code-only](#code-only)

<a id="escalation"></a>
### escalation

*Also:* suspect → disconnected, grace period, escalate_after_grace

*(EXTENSION-NETWORK)* The write that moves a suspect peer to disconnected when it has not reconnected by the end of a grace period (timeout_ms). It is owed by the failure episode, not the connection — losing the connection must not cancel it — and it keeps the reason that opened the episode. — **Home:** NETWORK §5.4a.

*See also:* [failure episode](#failure-episode), [connected / suspect / disconnected](#connected-suspect-disconnected), [detection bound](#detection-bound), [eviction](#eviction)

<a id="established-establishment"></a>
### established / establishment

*(channel)* The channel is established when its binding's exchange completes; each binding states when (for `plain`, when the responder's opening is sent and received). Only then does the responder send its first frame. — **Home:** core §4.1; CHANNEL-PLAIN §2.

*See also:* [established / establishment](#established-establishment)

<a id="establishment-trigger"></a>
### establishment trigger

*Also:* profile-driven, rendezvous-driven

*(EXTENSION-SIGNALING)* What causes a WebRTC establishment: either profile-driven, resolving a target whose best profile is webrtc, or rendezvous-driven, two peers meeting at a rendezvous key agreed out of band. A rendezvous-driven establishment is symmetric and adds a reciprocal grant. — **Home:** SIGNALING §6.5.

*See also:* [WebRTC substrate](#webrtc-substrate), [live-establishment seam](#live-establishment-seam)

<a id="evaluate-step"></a>
### evaluate() step

*Also:* logical step, evaluation step

*(EXTENSION-COMPUTE)* The unit of the operations budget: one per call to `evaluate()`, tail calls included; resolving a hash costs nothing. Any engine must count the steps the reference would, so `budget_exhausted` happens at the same point on every peer. — **Home:** COMPUTE §4.2.
*Not to be confused with:* Not a host instruction or engine step: compiled or fused code must charge the logical count.

*See also:* [budget](#budget), [materialized-boundary equivalence](#materialized-boundary-equivalence), [evaluation-limit codes](#evaluation-limit-codes)

<a id="evaluation-order"></a>
### evaluation order

*Also:* order of evaluation

*(EXTENSION-COMPUTE)* The order compute fixes for determinism: `compute/let` bindings in declaration order, `compute/apply` arguments and `compute/construct` fields in ECF canonical map-key order, and `left` before `right` for inline types. — **Home:** COMPUTE §8.2.

*See also:* [determinism](#determinism), [binding](#binding), [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="evaluation-scope"></a>
### evaluation scope

*(core)* The values an entity-native handler's expression can read — the request's operation, params, resource and caller capability. — **Home:** core §6.1.

*See also:* [entity-native handler](#entity-native-handler), [evaluation timestamp t](#evaluation-timestamp-t)

<a id="evaluation-timestamp-t"></a>
### evaluation timestamp t

*Also:* t

*(core)* The single time `t` at which a capability verdict is judged: sampled once per verdict and applied to every link's validity check, so it is a declared input to the verdict rather than hidden state. — **Home:** core §5.10.

*See also:* [verdict](#verdict), [validity](#validity), [skew](#skew)

<a id="evaluation-limit-codes"></a>
### evaluation-limit codes

*Also:* budget_exhausted, depth_exceeded, cascade_limit

*(EXTENSION-COMPUTE)* The three error codes that report a limit: `depth_exceeded` behaves like any error in a contained position because its counter is restored per element, while `budget_exhausted` and `cascade_limit` short-circuit everywhere because their counters are not. — **Home:** COMPUTE §3.5.

*See also:* [budget](#budget), [depth](#depth), [contained position](#contained-position), [frozen](#frozen)

<a id="event-type"></a>
### event type

*Also:* created, updated, deleted, accessed

1. *(EXTENSION-HISTORY)* The kind of event a history transition records: the same three kinds for writes, plus accessed for an audited read. — **Home:** HISTORY §2.1.

2. *(EXTENSION-SUBSCRIPTION)* The kind of change a subscription notification reports: created (an entity stored at a path that had none), updated (an entity replaced), or deleted (an entity removed). A subscription lists the kinds it wants; by default all three. — **Home:** SUBSCRIPTION §9.1.
   *Not to be confused with:* The core's tree-change event names the middle kind 'modified'; these extensions spell it 'updated'.

*See also:* [tree-change event](#tree-change-event), [notification](#notification), [transition](#transition), [accessed](#accessed)

<a id="eviction"></a>
### eviction

*Also:* evict, evict-without-demote, connection eviction

*(EXTENSION-NETWORK)* Dropping a peer's connection from those the dispatch layer holds: after a transport error on a connection believed active, which also demotes the peer to suspect, or on the store-and-forward and relay-forward paths, which evict without demoting. — **Home:** NETWORK §5.4a. ***Definition owed.***

*See also:* [bound](#bound), [escalation](#escalation), [failure episode](#failure-episode)

<a id="exchange"></a>
### exchange

*Also:* key exchange, handshake, exchange attempt, coordination exchange

1. *(channel)* A channel binding's opening handshake: the messages that establish the channel and its binding value, before any frame is sent. Its cost in bytes and time is declared by each binding. — **Home:** core §4.0, §4.1; CHANNEL-ECS §2. ***Definition owed.***

2. *(EXTENSION-SIGNALING)* In the punch: one coordination round trip through a carrier. An exchange attempt is a fresh nonce, a fresh candidate gathering against a reflector and a fresh round trip; it loads third parties, so its budget (three by default) is capped and must not nest inside a reconnect loop's. — **Home:** SIGNALING §7.2.1.
   *Not to be confused with:* Not a crossing retry, which only re-dials the counterpart.

*See also:* [channel binding](#channel-binding), [binding value](#binding-value), [crossing retry](#crossing-retry), [punch](#punch), [carrier](#carrier)

<a id="exclude"></a>
### exclude

*Also:* exclude_types

*(EXTENSION-REVISION)* In a revision config: patterns — paths relative to the prefix, or entity types for exclude_types — whose matches are left out of every version's trie and are not transferred; a write matching exclude also makes no version. — **Home:** REVISION §2.4.
*Not to be confused with:* Not a grant's or a request's exclude. The patterns use glob_match, not the protocol's pattern rule.

*See also:* [scope](#scope), [resource](#resource), [effective](#effective), [grant](#grant), [caller exclude](#caller-exclude), [glob_match](#globmatch), [revision config](#revision-config), [auto-version](#auto-version)

<a id="exclusion"></a>
### exclusion

*Also:* role exclusion, exclusion entity, excluded, exclusion subtree, exclusion precedence, exclusion propagation, propagation window

*(EXTENSION-ROLE)* An entity at `system/role/{context}/excluded/{peer_id_hex}` that denies a peer all role-derived access in a context, whatever capabilities it holds. It is enforced in three layers, takes precedence over the peer's assignments, and spreads to other peers by ordinary sync. — **Home:** ROLE §2.3.
*Not to be confused with:* Not the `exclude` half of a scope: that removes paths from a grant or request; this is a per-peer denial record.

*See also:* [three-layer exclusion model](#three-layer-exclusion-model), [is_excluded](#isexcluded), [fleet-wide reactive sweep](#fleet-wide-reactive-sweep), [context](#context)

<a id="execute"></a>
### EXECUTE

*Also:* `system/protocol/execute`

*(core)* The protocol's one request message — an operation on a URI, with params, an optional resource, the author and its capability — dispatched to a handler by path. EXECUTE and EXECUTE_RESPONSE are the only two wire message types. — **Home:** core §3.2, §3.3.
*Not to be confused with:* Not a command or code-execution primitive: every operation, including reads, is an EXECUTE.

*See also:* [EXECUTE_RESPONSE](#executeresponse), [envelope](#envelope), [dispatch](#dispatch), [operation](#operation), [request](#request), [status](#status)

<a id="executeresponse"></a>
### EXECUTE_RESPONSE

*(core)* The answer to an EXECUTE, carrying status and a result entity; it is always signed by its responder and names the request it answers. — **Home:** core §3.3.

*See also:* [EXECUTE](#execute), [request](#request), [status](#status), [envelope](#envelope)

<a id="execution-context"></a>
### execution context

*(EXTENSION-HISTORY)* What the writing handler supplies with a tree write and the history extension records in a transition: the author, the capability that authorized the write (and the caller's capability when different), the handler pattern, the operation and the chain_id, plus the clock state when the clock extension is installed. — **Home:** HISTORY §1, §5.1. ***Definition owed.***

*See also:* [transition](#transition), [author](#author), [emission context](#emission-context)

<a id="executor-local"></a>
### executor-local

*(EXTENSION-REVISION)* Said of an operation whose implicit referents — here the current head and the content store — are always those of the peer that executes it, however it was dispatched, so it can be dispatched across peers without ambiguity. — **Home:** REVISION §4.4.19.

*See also:* [fetch-diff](#fetch-diff), [dispatch](#dispatch)

<a id="exhaustion"></a>
### exhaustion

*Also:* exhausted, finite continuation

*(EXTENSION-CONTINUATION)* The end of a finite continuation or join: when `remaining_executions` reaches 0 the entity must be deleted in the same conditional write as the last decrement, so the path then resolves to absent on every peer. — **Home:** CONTINUATION §3.4.

*See also:* [remaining_executions](#remainingexecutions), [standing continuation](#standing-continuation), [abandon](#abandon)

<a id="expected-signer"></a>
### expected signer

*(core)* The identity a verifier expects to have signed something — an EXECUTE's `author`, a capability's `granter`, or the signer an extension names. A signature is always checked under that identity's key, never under a key the signature entity names or carries. — **Home:** core §3.5.

*See also:* [signature](#signature), [author](#author), [granter](#granter)

<a id="experimental-range"></a>
### experimental range

*(core)* Code values (`0xF0`–`0xFD` for hash formats and key types) a deployment may allocate locally without coordination. A peer may use them by local agreement and may refuse them. — **Home:** core §1.2, §1.5.

*See also:* [format code](#format-code), [reserved](#reserved)

<a id="expiresat"></a>
### expires_at

*Also:* signed lifetime, request_expired, capability_expired

1. *(core)* On a request: the author's signed deadline. The request is expired at or past `expires_at` plus the skew allowance and is refused `403 request_expired`; an unprotected request must carry one. — **Home:** core §3.2.

2. *(core)* On a capability: the end of its validity, an exclusive upper bound (expired at or past `expires_at` plus skew). Absent means the capability does not expire. — **Home:** core §5.6, §5.5, §3.6.
   *Not to be confused with:* Not inclusive: at exactly `expires_at` (plus skew) the capability is already expired.

3. *(core)* On a policy entry: the time after which the entry, set by `configure`, grants nothing, and no later than which a token minted under it expires. — **Home:** core §4.4, §6.2. ***Definition owed.***

4. *(EXTENSION-RELAY)* On a relay forward request: the originator's deadline copied into the outer request where a relay may read it. It has no authority; on a fallback store it becomes the entry's expiry, clamped by the retention ceiling and never extended. — **Home:** RELAY §3.1.
   *Not to be confused with:* Not the request's signed expires_at, which lives inside the inner envelope.

5. *(EXTENSION-RELAY)* On a Mode S store entry: the end of its storage lifetime. At or after it the entry no longer surfaces on a poll, whether or not it has been reclaimed; it has no effect on a live forward. — **Home:** RELAY §3.1; RELAY §4.2.

*See also:* [skew](#skew), [validity](#validity), [capability](#capability), [policy entry](#policy-entry), [unprotected request](#unprotected-request), [retention ceiling](#retention-ceiling), [live](#live), [store-entry](#store-entry)

<a id="explicit-eval"></a>
### explicit eval

*Also:* eval, system/compute:eval, explicit eval path, caller-driven path

*(EXTENSION-COMPUTE)* Evaluating an expression on request: an EXECUTE of `system/compute:eval` naming the expression's path, evaluated under the caller's capability. It is the caller-driven path, as opposed to reactive re-evaluation under an installation grant. — **Home:** COMPUTE §3.2; COMPUTE §2.1. ***Definition owed.***

*See also:* [`ctx.capability`](#ctx-capability), [compute](#compute)

<a id="exporter"></a>
### exporter

*(channel)* In the `tls13` binding, the binding value: the TLS exporter for channel binding (RFC 9266, label `EXPORTER-Channel-Binding`, 32 bytes), and nothing else. — **Home:** CHANNEL-TLS13 §4.

*See also:* [binding value](#binding-value), [channel binding](#channel-binding)

<a id="expression"></a>
### expression

*Also:* compute expression, expression entity, expression graph, expression_uri

*(EXTENSION-COMPUTE)* An entity whose type is one of compute's expression types; it is evaluated rather than returned when read through a lookup. Closures, scopes, results and errors are value types, not expressions. — **Home:** COMPUTE §4.7; COMPUTE §2.1.
*Not to be confused with:* Not a string of source text: an expression is a content-addressed entity whose fields reference sub-expressions by hash.

*See also:* [closure](#closure), [subgraph](#subgraph), [compute](#compute), [dependency](#dependency), [expression graph](#expression-graph)

<a id="expression-graph"></a>
### expression graph

*(EXTENSION-COMPUTE)* The expressions reachable from a root expression through hash references in their data; an installed subgraph is the graph reachable from its root. — **Home:** COMPUTE §3.3. ***Definition owed.***

*See also:* [expression](#expression)

<a id="extended-primitive"></a>
### extended primitive

*Also:* structured primitive

*(NTS)* A type that extends a primitive type, narrowing its meaning by name while encoding exactly as that primitive (e.g. `system/tree/path` extends `primitive/string`). — **Home:** NTS §5.5.2.

*See also:* [extends](#extends), [type](#type)

<a id="extends"></a>
### extends

*(NTS)* The single-parent inheritance field of a type definition: the child gains all the parent's fields and may add new ones, but must not redefine any. It also fixes encoding — a type that extends a primitive encodes as that primitive. — **Home:** core §2.9; NTS §2.2; CBOR §7.6.2.
*Not to be confused with:* Not object-oriented inheritance: no overriding, no methods, no polymorphic dispatch.

*See also:* [type](#type), [extended primitive](#extended-primitive), [effective](#effective), [field-spec](#field-spec)

<a id="extensibility-hook"></a>
### extensibility hook

*Also:* extensibility hooks, hooks, live hooks

1. *(core)* One of three mechanisms a conformant peer must keep present and reachable even when nothing uses them: handler registration (`register`/`unregister`), handler-initiated outbound dispatch, and the emit pathway. Together they are the core's contract with what is layered above it, and must not be stubbed. — **Home:** core §6.13; core §9.
   *Not to be confused with:* Not callbacks a user installs: they are core surfaces that must stay reachable.

2. *(core)* One of the mechanisms the core MUST keep present and working even when nothing uses them (handler registration, handler-initiated outbound dispatch, and a third in §6.13); they are the core's contract with what is layered above it. — **Home:** core §6.13; core §9.
   *Not to be confused with:* Not callbacks a user installs: they are core surfaces that must stay reachable.

*See also:* [emit pathway](#emit-pathway), [dispatch](#dispatch), [extension](#extension)

<a id="extension"></a>
### extension

*Also:* extensions

1. *(core)* An optional specification layered on the core, adding types, handlers and operations through the core's hooks. A peer need not run any; the core does not favour the published ones over a builder's own. — **Home:** core §9, §6.13. ***Definition owed.***
   *Not to be confused with:* Not a file extension and not the type-system `extends` field.

2. *(core)* An additional member an extension defines on the EXECUTE. It is inside the signed root, and a peer not running the extension ignores it. — **Home:** core §5.2.

*See also:* [layer](#layer), [extension contract](#extension-contract), [dependency contract](#dependency-contract)

<a id="extension-contract"></a>
### extension contract

*(core)* An extension may add Layer 2 checks after the core capability verdict, but must not change that verdict itself. — **Home:** core §5.10.

*See also:* [extension](#extension)

<a id="external-system-bridge"></a>
### external-system bridge

*(EXTENSION-REVISION)* A handler that translates between the version DAG and tree snapshots and an outside system's history model, such as Git commits and trees. The revision extension only sketches one. — **Home:** REVISION §10.2.
*Not to be confused with:* Not the core's translation between an implementation's internal form and the wire, and not a content-address-space bridge.

*See also:* [bridge](#bridge)

<a id="extract"></a>
### extract

*Also:* system/tree:extract, extract completeness, re-rooting

1. *(EXTENSION-CONTINUATION)* In a continuation transform, a dotted path into the incoming result; the value found there replaces the result for the rest of the processing. A missing path leaves the original result in place. — **Home:** CONTINUATION §2.2.
   *Not to be confused with:* Not the tree's `extract` operation, which returns an envelope of entities under a prefix.

2. *(EXTENSION-TREE)* The tree operation that bundles a subtree for transfer: an envelope whose root is a snapshot of the bindings under a prefix (optionally narrowed by a paths filter) and whose included map holds every trie node and every locally held entity those bindings name. Ingest is its reverse. — **Home:** TREE §6; core §3.3.
   *Not to be confused with:* Not a file-archive export: the result is a content-addressed envelope, and walking its root must reach nothing outside included.

3. *(core)* The peer a URI targets — the first segment of its dispatch path. In a `peers` dimension check it is the peer under test. — **Home:** core §5.2.

*See also:* [envelope](#envelope), [dotted path](#dotted-path), [select](#select), [transform](#transform), [snapshot](#snapshot), [paths filter](#paths-filter), [merge](#merge)

<a id="f-section"></a>
## F

<a id="fail-closed"></a>
### fail-closed

*Also:* fail-open, restriction-bearing, fail-visible

1. *(core)* Refusing when in doubt: a check that cannot reach a positive answer — an unresolvable reference, an unreadable grant, an invalid path — denies rather than allows. Its opposite, fail-open, is named as a defect wherever it would widen authority. — **Home:** core §5.4, §3.5. ***Definition owed.***

2. *(core)* For an unknown field: a field inside a restriction-bearing container (`delegation_caveats`, `constraints`) that the reader does not understand denies, because it might narrow; an unknown field anywhere else is ignored. — **Home:** core §2.10.
   *Not to be confused with:* Here fail-closed applies to fields a reader does not understand, not only to failures.

3. *(EXTENSION-RELAY)* Of a relay operation that errors: it performs no partial effect, meaning no forward, no store and no dequeue. — **Home:** RELAY §4.3.

*See also:* [delegation caveats](#delegation-caveats), [DENY](#deny), [deliver or signal](#deliver-or-signal)

<a id="fail-closed-unbind"></a>
### fail-closed unbind

*Also:* phase 2a unbind, phase 2a

*(EXTENSION-IDENTITY)* The fail-closed step of `process_attestation`: an identity attestation bound by a cross-peer arrival that fails verification is unbound again. It is skipped for a local create and an invoked `process_attestation`, and never unbinds a revocation. — **Home:** IDENTITY §6.3.

*See also:* [process_attestation](#processattestation), [arrival](#arrival), [revocation](#revocation)

<a id="failingsince"></a>
### failing_since

*(EXTENSION-NETWORK)* The one retry-state field of a peer's status record: the time the peer went from connected to suspect or disconnected, cleared when it is connected again. The backoff schedule is computed from it, and because it is durable a restarted peer resumes at the right point in the schedule. — **Home:** NETWORK §2.2.1.

*See also:* [backoff](#backoff), [attempt](#attempt), [failure episode](#failure-episode)

<a id="failure-episode"></a>
### failure episode

*Also:* episode

*(EXTENSION-NETWORK)* The period from a peer's demotion until it is connected again, opened by an idle keepalive miss or a transport error; failing_since marks its start. The escalation to disconnected is owed only while the status is still suspect. — **Home:** NETWORK §5.4a.

*See also:* [escalation](#escalation), [failing_since](#failingsince), [connected / suspect / disconnected](#connected-suspect-disconnected)

<a id="fallback"></a>
### fallback

*Also:* relay fallback, relay ladder, RELAY Mode-C, RELAY Mode-S, RELAY Mode-F

*(EXTENSION-SIGNALING)* What a peer uses when a punch fails or the two peers share no punch substrate: RELAY's async inbox or live circuit, which preserve correctness and lose only the direct path. These are an opt-in tier, never always-on infrastructure; RELAY's forward mode is an alternate carrier, not a fallback. — **Home:** SIGNALING §10.

*See also:* [punch](#punch), [carrier](#carrier), [substrate](#substrate)

<a id="fallback-re-resolve"></a>
### fallback re-resolve

*Also:* is_fallback_reresolve, transport-fallback re-resolve, transport-fallback loop

*(EXTENSION-REGISTRY)* Resolving a peer's original name again when its cached transports fail, to get fresh ones before retrying. It re-resolves the name held in session state, never a reverse lookup from the peer-id, and is tagged in the resolution log. — **Home:** REGISTRY §2.3.

*See also:* [resolver-handler contract](#resolver-handler-contract), [binding](#binding)

<a id="fast-forward"></a>
### fast-forward

*Also:* fast_forward

*(EXTENSION-REVISION)* The merge outcome when the local head is at or behind the incoming version: the head moves to that version and its changes, its conflict records included, are applied to the tree, with no merge version made. — **Home:** REVISION §4.4.4. ***Definition owed.***

*See also:* [merge](#merge), [divergence](#divergence)

<a id="federation"></a>
### federation

*Also:* partnership group, partnership, federation hops

1. *(EXTENSION-GROUP)* Addressing and resolution across organizations, such as one group's member reaching another group's member by name; GROUP adds no mechanism and leaves it to the registry layer. — **Home:** GROUP §7.3. ***Definition owed.***
   *Not to be confused with:* Not federated login (SAML, OpenID Connect) or federated servers.

2. *(EXTENSION-GROUP)* A partnership group formed by two or more groups, whose members come from the parent groups; its agents must be able to verify those members' agents, by per-member sharing or bulk attestation sync. — **Home:** GROUP §7.4. ***Definition owed.***

*See also:* [bulk attestation sync](#bulk-attestation-sync), [per-member individual sharing](#per-member-individual-sharing), [cascading membership](#cascading-membership), [registry](#registry)

<a id="fetch"></a>
### fetch

*Also:* revision/fetch, since

*(EXTENSION-REVISION)* The revision operation that downloads a remote peer's version entries for a prefix, with each version's root trie node, without applying them. Its since is a watermark: only versions newer than it are returned. — **Home:** REVISION §4.4.6.
*Not to be confused with:* Unlike Git fetch it brings no data; that comes by fetch-entities. Its since is exclusive and walks newer, unlike log's start_at.

*See also:* [fetch-entities](#fetch-entities), [pull](#pull), [log](#log), [fetch-diff](#fetch-diff)

<a id="fetch-diff"></a>
### fetch-diff

*Also:* revision:fetch-diff, content closure, closure bundle

*(EXTENSION-REVISION)* The revision operation that returns, in one envelope, the entities and trie nodes that changed between a version the caller already has and the executing peer's current head; the caller applies it with tree merge. — **Home:** REVISION §4.4.19.
*Not to be confused with:* Applying it mirrors content only; it does not advance the follower's version DAG.

*See also:* [diff](#diff), [executor-local](#executor-local), [fetch](#fetch)

<a id="fetch-entities"></a>
### fetch-entities

*Also:* hash validation

*(EXTENSION-REVISION)* The revision operation that returns entities by hash, but only hashes that appear in the trie of a version root in the prefix's DAG; clients call it repeatedly to walk a fetched trie down to the data. — **Home:** REVISION §4.4.7.

*See also:* [fetch](#fetch), [pull](#pull), [trie](#trie)

<a id="field-index"></a>
### field index

*Also:* field_filters, type-index scan fallback, fallback scan, index partition

*(EXTENSION-QUERY)* An index from `(type, field, value)` to the entities with that value. It exists only for configured `(type, field)` pairs; a field filter on an un-indexed field falls back to scanning every entity of the type. — **Home:** QUERY §2.4.

*See also:* [secondary index](#secondary-index), [type index](#type-index), [adaptive index promotion](#adaptive-index-promotion)

<a id="field-spec"></a>
### field-spec

*Also:* field specification, system/type/field-spec, type_ref

*(NTS)* The specification of one field in a type definition: its value's type (exactly one of `type_ref`, `array_of`, `map_of`, `union_of` or `type_param`), whether it is optional, and related options. Zero or more than one of the five is an error. — **Home:** core §2.2; NTS §4.2.

*See also:* [type definition](#type-definition), [extends](#extends), [optional](#optional)

<a id="findsignaturebysigner"></a>
### find_signature_by_signer

*(EXTENSION-ATTESTATION)* The lookup every identity signature check uses: a candidate is looked for in the request's included, then at the signer's invariant pointer, then from the signer or a holder of its tree, and counts only if its bytes verify over the statement's hash under the signer's key. — **Home:** ATTESTATION §4.0.
*Not to be confused with:* Not a lookup by field match: no field of the signature entity decides it, and a candidate that does not verify is not found.

*See also:* [invariant pointer](#invariant-pointer), [keep](#keep), [entitled signers](#entitled-signers), [signature](#signature)

<a id="fireat"></a>
### fire_at

*Also:* punch-sync, rtt

*(EXTENSION-SIGNALING)* The punch-sync field telling the receiving peer when to fire: a delay in unsigned milliseconds from the moment it receives the message, never a timestamp. The initiator measures the carrier round trip and picks a delay of at least half of it. — **Home:** SIGNALING §7.2.
*Not to be confused with:* Not a wall-clock instant: peers' clocks are not assumed synchronized.

*See also:* [punch](#punch), [simultaneous open](#simultaneous-open), [coordination message](#coordination-message)

<a id="fixed-point"></a>
### fixed point

*Also:* the write's fixed point

*(EXTENSION-IDENTITY)* The point after a write's last binding. Where one write binds several identity attestations they are judged there, and process_attestation's local capability effects run there once for the statements still accepted, so the order of binding changes no verdict. — **Home:** IDENTITY §6.3. ***Definition owed.***
*Not to be confused with:* Not a mathematical fixed point of an iteration.

*See also:* [arrival](#arrival), [process_attestation](#processattestation)

<a id="fixture"></a>
### fixture

*Also:* fixture file, conformance-vectors.cbor

*(CBOR)* The file of ECF conformance vectors that an implementation must pass: a canonical-ECF CBOR array of vector maps, declared in the encoding specification's header. — **Home:** CBOR Appendix E.2.

*See also:* [vector](#vector), [encode_equal / decode_reject](#encodeequal-decodereject)

<a id="fleet"></a>
### fleet

*Also:* fleet boundary, cross-fleet

*(EXTENSION-IDENTITY)* The peers that act for one identity — its agents. Internal identity state syncs among them and never crosses the fleet boundary; role exclusion is meant to hold on every peer of the fleet. — **Home:** IDENTITY §5.2. ***Definition owed.***
*Not to be confused with:* Not a cluster of servers under one operator: it is the set of agents of one identity.

*See also:* [agent](#agent), [identity](#identity), [fleet-wide reactive sweep](#fleet-wide-reactive-sweep)

<a id="fleet-wide-reactive-sweep"></a>
### fleet-wide reactive sweep

*Also:* write-origin discrimination

*(EXTENSION-ROLE)* When an exclusion entity arrives at a peer by sync, that peer must revoke every capability stored in its own role-derived subtree for the excluded peer in that context, whichever peer issued it. — **Home:** ROLE §6.5.

*See also:* [exclusion](#exclusion), [three-layer exclusion model](#three-layer-exclusion-model), [role-derived capability](#role-derived-capability)

<a id="floor"></a>
### floor

*Also:* SHOULD floor, browser's floor, conformance floor, discovery floor, floor binding, floor format, floor hash, reference evaluator

1. *(EXTENSION-COMPUTE)* In COMPUTE: the reference evaluation algorithm of §4. A peer that implements it and the §10.1 requirements is fully conformant; any alternate engine is measured against it. — **Home:** COMPUTE §11.
   *Not to be confused with:* Not a minimum performance level: it is the evaluator whose outputs define correct.

2. *(EXTENSION-NETWORK)* The browser's floor: the least channel binding a browser peer can use, ecs over wss://. — **Home:** NETWORK §6.5.2b. ***Definition owed.***

3. *(EXTENSION-NETWORK)* The behaviour a peer keeps when no extension is registered behind a dispatch seam — queue or unreachable error, unchanged. — **Home:** NETWORK §10.2. ***Definition owed.***

4. *(core)* What every peer supports so any two can interoperate — SHA-256 content hashes (format `0x00`) and Ed25519 verification. Content and identity hashed under it are 'floor-format'. — **Home:** core §1.2a.
   *Not to be confused with:* Not a minimum security level: other algorithms may be stronger; the floor is the shared one.

5. *(core)* SHA-256 content hashing on the wire and Ed25519 verification, with `ecfv1-sha256` in its `hash_formats` and `ed25519` in its `key_types`; a floor peer's identity key is Ed25519. — **Home:** core §1.2a.

6. *(core)* `ecs` is the one channel binding every peer implements, and a peer that publishes any address publishes at least one for `ecs`. — **Home:** core §4.0a.

7. *(core)* The minimum scope a granter delivers to an authenticated peer (read `system/type/*` and `system/handler/*`, invoke `system/capability:request`), unioned with any policy entry. It is the granter's posture: empty for a peer that serves nothing. — **Home:** core §4.4.

8. *(EXTENSION-NETWORK)* The lowest sequence number a consumer still accepts for a peer's transport set once it has accepted a higher one, a defence against rollback. It is kept per peer id alone, never per source. — **Home:** NETWORK §6.5.1c.

*See also:* [floor-conformant](#floor-conformant), [ECFv1-SHA-256](#ecfv1-sha-256), [channel binding](#channel-binding), [policy entry](#policy-entry), [discovery](#discovery), [alternate engine](#alternate-engine), [materialized-boundary equivalence](#materialized-boundary-equivalence), [transport set](#transport-set), [additive, no-regression property](#additive-no-regression-property), [required floor](#required-floor)

<a id="floor-conformant"></a>
### floor-conformant

*Also:* [MUST · reach], reach requirement

*(core)* Said of a peer that meets every correctness and security requirement of the core and also every reach requirement (marked `[MUST · reach]`). Any two floor-conformant peers can always talk; a peer that is only conformant works with peers that share its choices. — **Home:** core §9.

*See also:* [conformance](#conformance), [conformance profile](#conformance-profile)

<a id="following"></a>
### following

*Also:* follower, revision-follow, going in

*(EXTENSION-REVISION)* Fetching another peer's versions of a prefix into this peer's content store and its remote pointer for that peer, by `fetch` in client mode and then `fetch-entities`, binding nothing in the live tree and leaving `head` where it is. **Going in** is a later `merge` of the remote pointer's version, at a time the follower chooses, and whether to go in is never the remote's choice; `pull` is both in one operation. — **Home:** REVISION §6.3.
*Not to be confused with:* Not `fetch-diff` applied with `tree:merge`, which mirrors content, carries no delete and moves no version (REVISION §4.4.19). The term *follow chain* for that composition is retired.

*See also:* [fetch-diff](#fetch-diff), [merge](#merge)

<a id="foreign-auth"></a>
### foreign auth

*(EXTENSION-NETWORK)* Restricting who may read a serving peer's http-poll routes by means outside the protocol — OAuth, HTTP Basic, mTLS or an API gateway in a reverse proxy. The routes carry no request authentication of their own; this is a deployment concern. — **Home:** NETWORK §6.5.6.

*See also:* [serve_scope](#servescope), [http-poll](#http-poll)

<a id="foreign-namespace"></a>
### foreign namespace

*Also:* foreign path

*(core)* The part of the tree under another peer's ID. A request arriving at a peer that names a foreign namespace is refused (`400 invalid_request`); only a sub-dispatch the peer itself originates may target one, and the `peers` dimension of the dispatching grant governs it. — **Home:** core §1.4, §6.5. ***Definition owed.***
*Not to be confused with:* Not a remote resource reached by forwarding: a peer serves only requests targeting itself.

*See also:* [namespace](#namespace), [dimension](#dimension), [dispatch](#dispatch)

<a id="foreign-granted-capability"></a>
### foreign-granted capability

*Also:* foreign-granter case

*(core)* A capability minted by one peer and presented at another. Its peer-relative resource patterns are read in its granter's namespace, so they never authorize the presenting peer's or the target's own namespace. — **Home:** core §5.5a.

*See also:* [frame](#frame), [granter](#granter), [capability](#capability)

<a id="form"></a>
### form

*Also:* system/group:form, form-request, form-result

*(EXTENSION-GROUP)* The group handler operation that creates a group: the group entity, its quorum, the controller certificate signed by that quorum, the group's published handle key, the first quorum-publish attestation, and the founding members' entries. The first `form` on a group runs under the bootstrap exemption. — **Home:** GROUP §6.2.

*See also:* [bootstrap exemption](#bootstrap-exemption), [group](#group), [post-state conformance](#post-state-conformance)

<a id="format-code"></a>
### format code

*Also:* format-code, content_hash_format, format name, hello string

1. *(core)* The leading varint of every content hash (and of a peer ID's key and hash type) naming how the value was made — for a content hash, the encoding and hash algorithm. It is part of the address, not a routing hint; codes are allocated in a registry with a status (production, validated, reserved, experimental). — **Home:** core §1.2; CBOR §4.3.
   *Not to be confused with:* Not a MIME type or file format: it is the first byte(s) of a hash and part of its identity.

2. *(core)* A capability chain's format code: the format of the capability entities' own content hashes. A chain is never extended with links under a different format. — **Home:** core §5.5.

*See also:* [content hash](#content-hash), [digest](#digest), [ECFv1-SHA-256](#ecfv1-sha-256), [experimental range](#experimental-range), [home format](#home-format), [format name](#format-name)

<a id="format-constraint"></a>
### format constraint

*Also:* `system/type/constraint/format`

*(EXTENSION-TYPE)* A string must be valid in a named format. The set of names is open; six are required (`uri`, `date-time`, `date`, `uuid`, `base58`, `re2`), and an unrecognized name fails closed. — **Home:** TYPE §4.5.

*See also:* [standard constraint](#standard-constraint)

<a id="format-name"></a>
### format name

*(CBOR)* A code's text form, used in `hash_formats` declarations and the display string (e.g. `ecfv1-sha256` for `0x00`). — **Home:** CBOR §4.4, core §8.2. ***Definition owed.***

*See also:* [format code](#format-code)

<a id="forward-continuation"></a>
### forward continuation

*Also:* system/continuation (type), closure

*(EXTENSION-CONTINUATION)* A continuation entity stored at a path that, when a result arrives there, dispatches one request built from its stored target, operation, resource and params plus the result. It does not wait for or return that request's response. — **Home:** CONTINUATION §2.1.
*Not to be confused with:* Not a call/cc-style reified stack and not an RPC: it is a stored dispatch description, fired once per arriving result.

*See also:* [continuation](#continuation), [join](#join), [suspended continuation](#suspended-continuation), [dispatch mode](#dispatch-mode), [completed forward dispatch](#completed-forward-dispatch), [remaining_executions](#remainingexecutions)

<a id="forwarder"></a>
### forwarder

1. *(EXTENSION-RELAY)* The peer that sends a `forward-request` to a relay and holds that relay's `relay-forward` grant; a fallback store at that relay runs under this grant. — **Home:** RELAY §5.5. ***Definition owed.***

2. *(EXTENSION-RELAY)* The relay currently doing the forwarding, on which the default fallback namespace is placed. — **Home:** RELAY §6.2.1. ***Definition owed.***

*See also:* [relay-side capability](#relay-side-capability), [Mode S fallback](#mode-s-fallback), [originator](#originator)

<a id="forwarding-plane"></a>
### forwarding plane

*Also:* routing plane

*(EXTENSION-RELAY)* The relay's part of travel: moving an envelope one hop. It is separate from the routing plane, the stored route table that answers "to reach D, who is next?", which a relay reads but never computes or fills. — **Home:** RELAY §6.8.

*See also:* [route table](#route-table), [next hop](#next-hop), [resolve_next_hop](#resolvenexthop)

<a id="founder-k-of-n"></a>
### founder K-of-N

*Also:* founder_k_of_n, governance-founder-k-of-n

*(EXTENSION-GROUP)* The governance pattern in which the quorum constituents are a fixed set of founders' controller keys, K of whom must sign operations on the group; day-to-day acts go through the group's controller key that the founder quorum certified. — **Home:** GROUP §5.1.

*See also:* [governance](#governance), [quorum](#quorum)

<a id="four-key-advanced"></a>
### four-key advanced

*Also:* multi-key advanced, 4-key advanced, four-key shape, hygiene rotation

*(EXTENSION-IDENTITY)* The optional identity shape with a separate identifier peer: contacts cache the identifier's key as the handle and the identifier signs agent certs, so the controller can rotate without contacts re-validating. — **Home:** IDENTITY §7.2.

*See also:* [three-key default](#three-key-default), [identifier](#identifier), [handle](#handle), [controller](#controller)

<a id="fourth-actor"></a>
### fourth actor

*Also:* origin, byte-server, party that serves the bytes

*(EXTENSION-REGISTRY)* The party that serves a registry's bytes when that is not the registry itself, such as a bucket, CDN or mirror. It cannot forge a signature or alter a body, but it can choose which signed artifact answers which read and can withhold artifacts, including revocations, undetectably. — **Home:** REGISTRY §6a.1a.
*Not to be confused with:* Not a trusted mirror: pinning a registry's key does not pin its host.

*See also:* [association check](#association-check), [ttl](#ttl), [by-target revocation index](#by-target-revocation-index), [coral reef](#coral-reef)

<a id="frame"></a>
### frame

*Also:* depth frame, evaluation frame, evaluator frame, frame_of, granter's frame, local frame, target's frame

1. *(core)* A frame of reference: the peer whose namespace a capability's peer-relative resource patterns are read in, which is the capability's granter (the evaluating peer for a multi-signature root). `frame_of` computes it; handler patterns and the `peers` default are read in the local frame. — **Home:** core §5.5a, §5.6. ***Definition owed.***
   *Not to be confused with:* Not a wire frame: the unit of the frame stream is a separate sense of the word.

2. *(EXTENSION-COMPUTE)* In COMPUTE: a unit of evaluator state, as in a capturable frame at a yield boundary or the depth frame a tail call reuses. — **Home:** COMPUTE §11.5; COMPUTE §4.1. ***Definition owed.***
   *Not to be confused with:* Not a wire frame or a frame of reference.

*See also:* [wire frame](#wire-frame), [granter](#granter), [foreign-granted capability](#foreign-granted-capability), [depth](#depth), [alternate engine](#alternate-engine)

<a id="frame-budget"></a>
### frame budget

*Also:* frame limit, transport-aware batching responsibility split

*(EXTENSION-CONTENT)* The largest frame the connection is configured to carry, read when a response is built. A content response that would exceed it includes the entities that fit, in request order, and lists the rest as `missing` for the requester to ask again. This is the server's duty; batching requests is separately the requester's. — **Home:** CONTENT §6.2. ***Definition owed.***
*Not to be confused with:* Not the core operation budget (work units): this is a size limit on one frame.

*See also:* [streaming chunk fetch](#streaming-chunk-fetch), [budget](#budget)

<a id="fresh-root"></a>
### fresh root

*Also:* new chain root, fresh bounds

*(EXTENSION-CONTINUATION)* The start of a new dispatch chain: `chain_depth` is set to 0 instead of inherited. It happens when a standing continuation fires on an external trigger with no triggering bounds, and on `resume`; `chain_id` is kept. — **Home:** CONTINUATION §3.9.

*See also:* [chain](#chain), [resume](#resume), [standing continuation](#standing-continuation), [advance authority](#advance-authority)

<a id="freshness"></a>
### freshness

*Also:* fresh, async, static-immutable+signed-pointer

1. *(core)* Whether data still reflects its author's current state. A signature proves who authored data, not that it is current; freshness needs a re-fetch from the authoritative peer or a subscription. — **Home:** core §1.4.
   *Not to be confused with:* Not request replay protection: whether a request is a replay is a separate question (core §1.4 non-interactive replay window, §4.2a; at-most-once is `EXTENSION-ONCE`).

2. *(EXTENSION-NETWORK)* The field of a transport profile naming its delivery model: live (a session carrying requests as they are made), async (store-and-forward), or static-immutable+signed-pointer (static files whose current root is found through a signed pointer). — **Home:** NETWORK §6.5.

*See also:* [signature](#signature), [subscription](#subscription), [live](#live), [transport profile](#transport-profile), [detection bound](#detection-bound), [freshness contract](#freshness-contract)

<a id="freshness-contract"></a>
### freshness contract

*(EXTENSION-NETWORK)* What a consumer may rely on about a peer's status being current — status connected plus the detection bound — in place of a heartbeat. — **Home:** NETWORK §5.4.1.

*See also:* [freshness](#freshness)

<a id="frontier"></a>
### frontier

1. *(EXTENSION-REVISION)* Of a path, under a set of heads: the writes to that path in their combined history that no other write to it descends from. One write is the file; several holding more than one entity are an open [conflict](#conflict). — **Home:** REVISION §3.5.
   *Not to be confused with:* Not `fetch`'s `frontier` parameter, which lists versions a walk begins at (REVISION §4.4.6).

2. *(EXTENSION-REVISION)* `fetch`'s parameter: versions the walk begins at, inclusive, instead of the head. — **Home:** REVISION §4.4.6.

*See also:* [per-path base](#per-path-base), [deciding members](#deciding-members), [sync merge](#sync-merge)

<a id="frozen"></a>
### frozen

*Also:* freeze, status: frozen

*(EXTENSION-COMPUTE)* The status of an installed subgraph after a structural failure (cascade limit, or an invalid installation grant): a `compute/error` is at its result path and reactive triggers are skipped until it is re-installed. Budget exhaustion does not freeze. — **Home:** COMPUTE §2.5; COMPUTE §7.3.
*Not to be confused with:* Not immutable or read-only: re-installation overwrites it to active.

*See also:* [subgraph](#subgraph), [re-installation](#re-installation), [evaluation-limit codes](#evaluation-limit-codes)

<a id="full-conformance-profile"></a>
### `full` conformance profile

*Also:* full profile

*(core)* The conformance profile of a peer that implements the core protocol plus some set of installed extensions, publishing and registering each one's types and handlers. — **Home:** core §9.0.
*Not to be confused with:* Not 'complete' or 'implements every extension': the set of extensions is arbitrary.

*See also:* [conformance profile](#conformance-profile)

<a id="function"></a>
### function

*Also:* identity function, cert function, properties.function, confer

*(EXTENSION-IDENTITY)* A peer's structural position in an identity graph — controller, agent, identifier or an app-defined value — established by an identity-cert naming the peer, never stored on the peer. A handoff or recovery inherits its target cert's function; a retirement confers none. — **Home:** IDENTITY §2.0.
*Not to be confused with:* Not a role: 'role' is reserved for the role extension's capability-grant assignments, and the two are orthogonal. Not a code function.

*See also:* [controller](#controller), [agent](#agent), [identifier](#identifier), [app-defined function](#app-defined-function), [identity-cert](#identity-cert)

<a id="g-section"></a>
## G

<a id="gap-detection"></a>
### gap detection

*Also:* reconcile, re-read

1. *(EXTENSION-NETWORK)* After subscriptions are restored, the subscriber compares each watched path's current hash with the last one a notification reported, to find changes made while disconnected that produced no notification. — **Home:** NETWORK §7.3.

2. *(EXTENSION-SUBSCRIPTION)* A subscriber's check that each notification's previous hash equals the last hash it knows for that path. A mismatch means a change was missed, and the subscriber re-reads current state with a get. Since notifications are best-effort, this is how missed changes are recovered. — **Home:** SUBSCRIPTION §5.5.

*See also:* [subscription restoration](#subscription-restoration), [drain](#drain), [notification](#notification), [per-subscription ordering](#per-subscription-ordering), [convergent mirroring](#convergent-mirroring)

<a id="generic-type"></a>
### generic type

*Also:* generics, type_params, type_args, type_param, generic parameter

*(NTS)* A type definition with `type_params`. A concrete type extends it by giving `type_args` that bind each parameter name to a concrete type; parameters are substituted before validation. — **Home:** NTS §6.6.

*See also:* [type definition](#type-definition), [inheritance](#inheritance)

<a id="get-request"></a>
### get-request

*(EXTENSION-CONTENT)* The recommended operation name for a domain handler that serves chunks of content it manages: given a blob hash and chunk hashes, it checks the blob is its own and the chunks are in it, and answers with a content response. It is a naming convention, not a system operation. — **Home:** CONTENT §4.2.

*See also:* [handler blob ownership](#handler-blob-ownership), [system/content:get](#system-content-get), [handler-centric access model](#handler-centric-access-model), [`system/content/get-request`](#system-content-get-request)

<a id="glare"></a>
### glare

*(EXTENSION-SIGNALING)* In WebRTC signaling: both peers having posted an offer at once, which is fatal to the browser's connection state machine. It is resolved by offerer determination. — **Home:** SIGNALING §6.5.

*See also:* [offerer determination](#offerer-determination), [WebRTC substrate](#webrtc-substrate)

<a id="globmatch"></a>
### `glob_match`

*Also:* glob_match forms

*(EXTENSION-REVISION)* The revision extension's own matcher for exclude, exclude_types and merge-config patterns. It has exactly four forms — `*`, `prefix/*` (subtree at any depth), `*suffix` (whole-subject suffix) and an exact literal — and any other pattern is refused when the config is written. — **Home:** REVISION §2.4.
*Not to be confused with:* Not a shell or gitignore glob: no `**` and no infix `*`. Not the protocol's matches_pattern, though form 2 agrees with it.

*See also:* [exclude](#exclude), [merge](#merge), [hash-determining](#hash-determining)

<a id="governance"></a>
### governance

*Also:* governance pattern, governance-spec, `system/group/governance-spec`

*(EXTENSION-GROUP)* The group entity's `governance` field, which names the pattern deciding who the group's quorum constituents are and how many must sign. Five patterns are recognized — founder K-of-N, admin set, all-members, on-chain, hierarchical — and a pattern may set different thresholds for routine and sensitive operations. — **Home:** GROUP §5.
*Not to be confused with:* Not a policy engine: it only selects the signer set and threshold.

*See also:* [admin set](#admin-set), [all-members](#all-members), [founder K-of-N](#founder-k-of-n), [on-chain governance](#on-chain-governance), [hierarchical governance](#hierarchical-governance), [quorum](#quorum)

<a id="graft"></a>
### graft

*Also:* independent DAG merge

*(EXTENSION-REVISION)* The first going-in between two histories of the same data that share no common write: the sync merge, in which every path the two bind differently is decided by the rule, and the derived version joins the two DAGs for later syncs. — **Home:** REVISION §3.6, §8.7.3. ***Definition owed.***

*See also:* [common ancestor](#common-ancestor), [merge](#merge)

<a id="grant"></a>
### grant

*Also:* grant entry, grant-entry, grants, handler's grant, handler grant, `system/capability/grant`

1. *(core)* One rule inside a capability token's `grants` array: which handlers may be called, which data paths reached, which operations performed, and optionally which peers, plus optional constraints and allowances. A grant the verifier cannot read authorizes nothing. — **Home:** core §3.6; NTS §9.9. ***Definition owed.***
   *Not to be confused with:* Not a whole permission set or role: a capability carries several grants and is authorized if some grant covers the request.

2. *(core)* A handler's grant: the capability created at registration and stored at `system/capability/grants/{pattern}`, which is the whole of that handler's own authority. A handler with an empty grant, or none, can perform no impure operation. — **Home:** core §6.8.

3. *(core)* To confer a capability on another identity, and the result that delivers it: `system/capability/grant` carries the token's hash, and the first one a connecting peer receives is its initial capability. — **Home:** core §3.6; core §4.4. ***Definition owed.***

*See also:* [capability](#capability), [id-scope](#id-scope), [include / exclude](#include-exclude), [granter](#granter), [grantee](#grantee), [handler](#handler), [initial capability](#initial-capability), [impure operation](#impure-operation), [grant scope](#grant-scope)

<a id="grant-derivation"></a>
### grant derivation

*Also:* `derive_grants`, derive_and_persist_tokens, grant template

*(EXTENSION-ROLE)* Turning a role assignment into capability tokens: read the assignment, check exclusion, read the role definition, fill in its template variables, and mint a capability for the assignee. The handler creating the assignment should trigger it, and the derivation must give the same result on every implementation. — **Home:** ROLE §5.1. ***Definition owed.***

*See also:* [role](#role), [template variable](#template-variable), [role-derived capability](#role-derived-capability), [exclusion](#exclusion)

<a id="grant-scope"></a>
### grant scope

*(core)* The scope a handler's grant is built from at registration, namely its `requested_scope` and `internal_scope`; it is empty when both are absent or empty. — **Home:** core §6.2.

*See also:* [grant](#grant)

<a id="grant-prompt-flow"></a>
### grant-prompt flow

*Also:* decision, `system/discovery/decision`, ignore, track, grant-limited, grant-more

*(EXTENSION-DISCOVERY)* Discovery's core interaction: when a backend surfaces a candidate, the user is asked to decide — ignore, track only, grant limited, or later grant more — and the choice is recorded as a `system/discovery/decision`. Nothing is admitted without a choice; discovery initiates the grant and the granting peer is its authority. — **Home:** DISCOVERY §2.
*Not to be confused with:* Not a new authorization mechanism: the grant is an ordinary capability rooted at the granting peer.

*See also:* [candidate](#candidate), [admission](#admission), [identity_hint](#identityhint), [trust](#trust)

<a id="grantee"></a>
### grantee

*Also:* leaf grantee, `unresolvable_grantee`

*(core)* The identity a capability is granted to. For the capability presented in a request (the leaf of its chain), the grantee must be the request's author: the capability must be granted to whoever presents it. — **Home:** core §5.2.
*Not to be confused with:* Not any holder: a capability presented by an identity other than its grantee is refused.

*See also:* [granter](#granter), [leaf](#leaf), [capability](#capability), [identity](#identity)

<a id="granter"></a>
### granter

*Also:* foreign granter, granter_peer_id, identity that issued a capability, root granter

*(core)* The `granter` field holds the content hash of the issuer's identity entity, or a multi-granter for a K-of-N root. It names the identity that issued the capability; in a chain the root's granter must be the local peer. — **Home:** core §3.6; core §5.5. ***Definition owed.***
*Not to be confused with:* Not the grantee (who the capability is granted to), and not every party in a chain: those are the in-chain granters.

*See also:* [grantee](#grantee), [multi-granter](#multi-granter), [in-chain granters](#in-chain-granters), [capability](#capability), [attenuation](#attenuation), [identity entity](#identity-entity)

<a id="group"></a>
### group

*Also:* groups, `group_id`, `system/group`, group handler

*(EXTENSION-GROUP)* An identity that represents several individuals together. It has its own quorum, controller's key, agents and optional identifier like any identity, with quorum constituents drawn from its members or admins under its governance; the group extension adds membership, subgroups, lifecycle and acting on the group's behalf. — **Home:** GROUP §1.
*Not to be confused with:* Not an access-control group (a set of users sharing permissions): it is an identity with its own keys, and membership grants nothing by itself.

*See also:* [identity stack](#identity-stack), [member](#member), [subgroup](#subgroup), [governance](#governance), [quorum](#quorum), [cluster](#cluster)

<a id="group-by"></a>
### group-by

*Also:* `system/compute/builtins/group-by`, `system/compute/group`

*(EXTENSION-COMPUTE)* The builtin that groups a collection by a key computed from each element. It returns system/compute/group entries, each with its key and members, ordered by first appearance; keys are equal when their canonical encodings are byte-identical. — **Home:** COMPUTE §3.5.

*See also:* [builtin](#builtin), [materialized](#materialized)

<a id="h-section"></a>
## H

<a id="handle"></a>
### handle

*Also:* handle key, contact-side handle, published handle, `old_handle`, `handle_cert`

*(EXTENSION-IDENTITY)* The peer key an identity's contacts cache as its identifier: the controller's key in the three-key default, the identifier's key in the four-key shape. It is published as a quorum-publish's published_handle; a cert that pins it is handle-bearing. — **Home:** IDENTITY §14.4.
*Not to be confused with:* Not a username or an opaque reference: it is a key, named by peer hash.

*See also:* [handle-bearing](#handle-bearing), [contacts entry](#contacts-entry), [identifier](#identifier), [controller](#controller)

<a id="handle-bearing"></a>
### handle-bearing

*Also:* `identity_is_handle_bearing`, not handle-bearing

*(EXTENSION-IDENTITY)* Said of an identity-cert with function identifier, or with function controller bound under system/identity/public/cert/; a rotation is handle-bearing if its target is. A handle-bearing cert carries the identity's handle to contacts and is outside controller confinement. — **Home:** IDENTITY §4.2.

*See also:* [handle](#handle), [controller confinement](#controller-confinement), [mode](#mode)

<a id="handler"></a>
### handler

*Also:* `system/handler`, handler entity, compiled handler, entity-native handler, domain handler, executing handler

1. *(core)* The `system/handler` entity bound at a pattern path: what dispatch finds by walking the tree. It points to the handler's interface and holds its private configuration (`max_scope`, `internal_scope`, `expression_path`). — **Home:** core §3.7; core §6.1.
   *Not to be confused with:* Not a callback or a process: it is an entity at a path, and only `system/handler` entities are dispatch targets.

2. *(core)* The body that runs a handler's operations: compiled code the peer bound itself (no `expression_path`) or an entity-native expression named by `expression_path`. Dispatch treats both identically. — **Home:** core §6.1; core §6.6. ***Definition owed.***

*See also:* [interface](#interface), [manifest](#manifest), [dispatch](#dispatch), [grant](#grant), [internal_scope](#internalscope), [handler resolution](#handler-resolution)

<a id="handler-blob-ownership"></a>
### handler blob ownership

*Also:* blob ownership validation, ownership validation, `validate_get_content`, `manages_blob`

*(EXTENSION-CONTENT)* A handler serving chunks must first confirm that the requested blob is reachable from an entity it manages, then that every requested chunk is in that blob, refusing otherwise, so it cannot serve arbitrary hashes from the shared content store. How it checks ownership is its own choice. — **Home:** CONTENT §4.4.

*See also:* [handler-centric access model](#handler-centric-access-model), [get-request](#get-request), [system content handler](#system-content-handler)

<a id="handler-mode"></a>
### handler mode

*Also:* closure mode

*(EXTENSION-COMPUTE)* The form of `compute/apply` that has `path` and `operation`: it builds a typed params entity from the args and dispatches an EXECUTE to that handler. The other form, closure mode, has `fn` and applies a closure; an apply has exactly one of the two. — **Home:** COMPUTE §2.1 (compute/apply).

*See also:* [closure](#closure), [dual-check](#dual-check), [builtin](#builtin), [params](#params)

<a id="handler-resolution"></a>
### handler resolution

*Also:* how dispatch finds a handler, longest prefix match, longest-prefix match, longest-prefix walk

*(core)* Finding the handler for a path by walking back from the canonicalized path segment by segment, checking each prefix for a bound `system/handler` entity; the first one found, the longest prefix, is the handler. It happens before the permission check. — **Home:** core §6.6; core §6.7.
*Not to be confused with:* Not DNS or name resolution, and not IP longest-prefix routing on bits or characters: the units are whole path segments, and only prefixes holding a handler entity count.

*See also:* [dispatch](#dispatch), [handler](#handler), [pattern](#pattern), [resolve / resolution](#resolve-resolution)

<a id="handler-centric-access-model"></a>
### handler-centric access model

*Also:* handler-mediated access, handler-mediated transfer

*(EXTENSION-CONTENT)* Content is reached through the handler that owns it: a caller with a capability for the handler's path gets that handler's content through the handler's own operations, with no content-specific capability; the handler returns the blob in the response and serves chunks only after its ownership check. — **Home:** CONTENT §4.1.

*See also:* [handler blob ownership](#handler-blob-ownership), [get-request](#get-request), [system content handler](#system-content-handler)

<a id="handler-entry-snapshot"></a>
### handler-entry snapshot

*(EXTENSION-ROLE)* Each role operation reads the role-definition state once, when the handler is entered, and acts on that snapshot; concurrent operations each run independently against their own. — **Home:** ROLE §4.4a.

*See also:* *re-derive*

<a id="handler-initiated-outbound-dispatch"></a>
### handler-initiated outbound dispatch

*Also:* outbound-dispatch seam, outbound seam

*(core)* The runtime facility through which a handler starts an EXECUTE to another peer, routed through the transport reentry contract. — **Home:** core §6.13.

*See also:* [origination](#origination), [transport reentry contract](#transport-reentry-contract)

<a id="handler-mediated-relaxation"></a>
### handler-mediated relaxation

*Also:* handler-mediated value verification, handler-mediated attenuation relaxation

*(core)* An optional mechanism in delegation: where the handler that owns a constraint or allowance key has verified that a child's value attenuates the parent's, the byte-equality check on that key may be relaxed. The result must be no wider than byte equality gives. — **Home:** core §5.6.

*See also:* [attenuation](#attenuation), [query grant constraints](#query-grant-constraints)

<a id="handler-owned-namespace"></a>
### handler-owned namespace

*(EXTENSION-REVISION)* A namespace whose only supported write path is a handler operation, so that write-time validation cannot be bypassed; a capability allowing direct tree put there is a deployment misconfiguration. — **Home:** REVISION §2.3.
*Not to be confused with:* Stronger than a managed namespace: others must not write it directly at all.

*See also:* [managed namespace](#managed-namespace), [merge](#merge), [revision config](#revision-config)

<a id="handshake"></a>
### handshake

*Also:* binding handshake

*(channel)* A channel binding's own cryptographic handshake (the Noise exchange in `ecs`, the TLS 1.3 handshake in `tls13`), which runs beneath the session and yields the binding value. — **Home:** CHANNEL-ECS §2; CHANNEL-TLS13 §2. ***Definition owed.***

*See also:* [connection handshake](#connection-handshake), [hello](#hello), [initiator / responder](#initiator-responder), [binding](#binding), [session](#session)

<a id="handshake-role"></a>
### handshake role

*(EXTENSION-SIGNALING)* After a punch, who runs which half of the connection handshake: the initiator sends HELLO as client, the responder serves. It follows the signaling role, not which socket won, and does not make either side listen-only. — **Home:** SIGNALING §7.4.1.
*Not to be confused with:* Not a socket role: both peers dial outbound.

*See also:* [initiator / responder](#initiator-responder), [signaling](#signaling), [simultaneous open](#simultaneous-open)

<a id="hash"></a>
### hash

*(core)* The second component of a peer-id, saying how the digest is derived from the public key (identity form: the digest is the key itself; SHA-256 form). It is not a content-hash format. — **Home:** core §1.5. ***Definition owed.***
*Not to be confused with:* Not `content_hash_format`: hash_type codes and content hash format codes are separate tables.

*See also:* [hash](#hash)

<a id="hash-reference"></a>
### hash reference

*(EXTENSION-QUERY)* A field of type `system/hash`: it names its referent by content hash, so the referent is fixed when the reference is made. The reverse hash index finds the entities holding one. — **Home:** QUERY §11.2.

*See also:* [path link index](#path-link-index), [dual reference](#dual-reference), [reverse hash index](#reverse-hash-index), [cascade](#cascade)

<a id="hash-tree-presence"></a>
### Hash Tree Presence

*Also:* `{namespace}/{hex(H)}`

*(EXTENSION-CONTENT)* The canonical way to give a content namespace members: each content hash published into it is bound in the tree at `{namespace}/{hex(H)}`, hex lowercase with the format-code byte included. Serving under a namespace is one tree lookup at that path; a hash not bound there is not found in that namespace even if the content store holds it. — **Home:** CONTENT §6.4.2.

*See also:* [namespace-scoped topology](#namespace-scoped-topology), [access shape](#access-shape), [namespace](#namespace)

<a id="hash-determining"></a>
### hash-determining

*(EXTENSION-REVISION)* Said of a configuration surface whose reading decides which bindings a version's trie holds, and so the version's hash. Peers reading it differently would make different versions from identical content, so its grammar is pinned and enforced at write time. — **Home:** REVISION §2.4.

*See also:* [glob_match](#globmatch), [exclude](#exclude)

<a id="hash-keyed-routing"></a>
### hash-keyed routing

*Also:* hash-keyed HAMT

*(EXTENSION-TREE)* How the trie places a binding: by successive five-bit slices of the SHA-256 of its relative key, so a key's position depends on its hash, not on its path segments. Bindings under one path prefix are scattered, and prefix reads use the location index, not the trie. — **Home:** TREE §3.1.

*See also:* [trie](#trie), [location index](#location-index), [canonical-normalize](#canonical-normalize)

<a id="hashable-basis"></a>
### hashable basis

*(NTS)* What a content hash is computed over: the canonical encoding of the entity's `{type, data}`. A field in `data` is therefore in the hashable basis; `content_hash` itself is not. — **Home:** NTS §10.1; core §7.1.

*See also:* [hash](#hash), [entity](#entity), [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="head"></a>
### head

*Also:* current head, head (of a publish chain), head binding, head of a publish chain, one of two heads, remote head, working head

1. *(EXTENSION-QUORUM)* A verifying quorum-publish that its quorum has not revoked and that no verifying publish supersedes. A reader relying on the publish chain uses the head; more than one head is a fork and determines nothing. Only a head seeds a contacts entry. — **Home:** QUORUM §3.3.
   *Not to be confused with:* Not a stored pointer: it is computed from the chain a reader holds.

2. *(EXTENSION-REGISTRY)* In the registry extension: the newest entity of a supersedes chain, the one a mutable pointer currently names, such as the current binding for a name or the current pending registration for a request. Earlier entities stay stored as history. — **Home:** REGISTRY §6.3. ***Definition owed.***

3. *(EXTENSION-REVISION)* The pointer to a prefix's current version: one hash per prefix, kept in the prefix's revision metadata. Commits, merges and checkouts move it; versions reachable from it are not collected. — **Home:** REVISION §6.1.
   *Not to be confused with:* Not necessarily the newest version in the DAG, only what the pointer names. 'HEAD' and 'head' are the same thing.

4. *(EXTENSION-REVISION)* A peer's current version for a prefix, especially another peer's (the remote head), learned by a status call. — **Home:** REVISION §4.4.9. ***Definition owed.***

*See also:* [head pointer](#head-pointer), [head-write atomicity](#head-write-atomicity), [quorum-publish](#quorum-publish), [by-name pointer](#by-name-pointer), [active branch](#active-branch), [detached HEAD](#detached-head), [orphan](#orphan), [supersedes chain](#supersedes-chain)

<a id="head-pointer"></a>
### head pointer

*(EXTENSION-HISTORY)* The tree binding at system/history/head/{path}, in the local peer's namespace, holding the hash of a path's latest transition. It is the only part of a history in the tree; the transitions themselves are in the content store. — **Home:** HISTORY §3.1.
*Not to be confused with:* Like a version-control HEAD, but one per tracked path; pruning never moves it.

*See also:* [transition chain](#transition-chain), [history](#history), [recursion prevention](#recursion-prevention)

<a id="head-write-atomicity"></a>
### head-write atomicity

*Also:* CAS+retry, single-writer serialization

*(EXTENSION-REVISION)* Every writer of a prefix's head must use compare-and-swap against the prior head or a mutex shared by all writers, so concurrent advances never leave an orphan version; a writer that loses the swap retries before touching the tree. — **Home:** REVISION §4.4.4.

*See also:* [head](#head), [orphan](#orphan), [auto-version](#auto-version)

<a id="held"></a>
### held

*Also:* hold, holds, `target_not_held`

1. *(core)* For the peer's own `keep`: a target is held while it is bound at a path in the peer's tree, or retained as an effect some specification declares. A kept signature lasts as long as its target is held. — **Home:** core §6.2.

2. *(core)* For a remote caller's `keep`: a target is held only when it is bound at the one path the request names, and `keep` answers held only at a path the caller may read. — **Home:** core §6.2; core §9.1.
   *Not to be confused with:* Not 'present in the content store': stored content with no declared reason is not held.

*See also:* [keep](#keep), [invariant pointer](#invariant-pointer), [signature](#signature), [held capability](#held-capability), [held socket](#held-socket)

<a id="held-capability"></a>
### held capability

*Also:* `held_capability`, held cap

*(EXTENSION-NETWORK)* The capability a remote peer granted this peer at authenticate or renew, kept in the session record for that peer so it survives disconnection and restart, and presented on later requests to that peer without waiting for a fresh grant. — **Home:** NETWORK §6.6. ***Definition owed.***
*Not to be confused with:* Not authority over this peer's own tree: it is authority to send to the remote peer, received from it.

*See also:* [held](#held), [session](#session)

<a id="held-socket"></a>
### held socket

*Also:* held outbound socket, held-connection client, `held_connection_client`

*(EXTENSION-NETWORK)* A connection a non-listening peer dialed and keeps open to us; we reach that peer by pushing down it. Such a peer is a held-connection client among the reachability classes. — **Home:** NETWORK §10. ***Definition owed.***

*See also:* [held](#held), [listener](#listener)

<a id="hello"></a>
### hello

*Also:* `system/protocol/connect/hello`, hello entity

*(NTS)* The responder's declaration: the root of its first frame on a session, naming its peer-id, protocols, clock and supported formats and key types. — **Home:** core §3.8; NTS §9.2.

*See also:* [handshake](#handshake), [initiator / responder](#initiator-responder), [identity-bound](#identity-bound)

<a id="hierarchical-governance"></a>
### hierarchical governance

*Also:* governance-hierarchical, authority walk, `governance_walk_cycle`

*(EXTENSION-GROUP)* The governance pattern for a subgroup in which some named operations also need the parent group's approval. Resolving authority walks up the parent chain, and the walk fails closed on a cycle or past the depth bound. — **Home:** GROUP §5.5.

*See also:* [subgroup](#subgroup), [parent](#parent), [governance](#governance)

<a id="hints"></a>
### hints

1. *(EXTENSION-REGISTRY)* On a resolve call: an optional opaque payload passed to the backend, such as a DNS resolver override; a backend may ignore it. — **Home:** REGISTRY §2.1. ***Definition owed.***

2. *(EXTENSION-REGISTRY)* On a resolver-chain entry: backend-scoped configuration, opaque except for pinned keys such as `max_ttl` and `neg_ttl`. — **Home:** REGISTRY §4. ***Definition owed.***

*See also:* [max_ttl](#maxttl), [backend](#backend)

<a id="history"></a>
### history

*(EXTENSION-HISTORY)* The history extension's per-path, per-peer record of changes: for each configured path, a chain of transitions reached through a head pointer. It supports audit, rollback and undo; it does not coordinate across peers or paths. — **Home:** HISTORY §1.
*Not to be confused with:* Not version control: no multi-path snapshots, merges or cross-peer synchronization; those belong to the revision extension.

*See also:* [transition](#transition), [transition chain](#transition-chain), [head pointer](#head-pointer), [history-enabled path](#history-enabled-path), [rollback](#rollback)

<a id="history-enabled-path"></a>
### history-enabled path

*Also:* history configuration, `system/history/config`, `pattern_exclude`

*(EXTENSION-HISTORY)* A path the history extension records transitions for: the most specific system/history/config whose pattern matches it is enabled, its pattern_exclude does not exclude the path, and the event's type is configured. History is opt-in; an excluded path does not fall back to a less specific configuration. — **Home:** HISTORY §2.2. ***Definition owed.***
*Not to be confused with:* A configuration pattern of * states scope, not a request to record the peer's own bookkeeping writes; such paths are left out by naming them in pattern_exclude.

*See also:* [pattern specificity](#pattern-specificity), [`canonicalize_pattern`](#canonicalizepattern), [history](#history)

<a id="holder"></a>
### holder

*(EXTENSION-RELAY)* A peer that serves an entity another peer authored and signed, such as a registry, a relay or a cache serving an inbox-relay declaration. It must serve the signature with the entity; it can serve or withhold the bytes but cannot forge or redirect them, so it needs no trust. — **Home:** RELAY §3.5. ***Definition owed.***
*Not to be confused with:* Not the holder of a capability or a key: it holds copies of someone else's signed entity.

*See also:* [self-certifying](#self-certifying), [inbox-relay declaration](#inbox-relay-declaration), [held](#held)

<a id="home-format"></a>
### home format

*Also:* home content format, peer home format

*(core)* The content hash format a peer authors and stores its own content under, a deployment property defaulting to SHA-256 (code 0x00). It can differ from the format negotiated for a session. — **Home:** core §1.2.

*See also:* [content hash](#content-hash), [identity entity](#identity-entity), [active content_hash_format](#active-contenthashformat)

<a id="hop"></a>
### hop

*(EXTENSION-RELAY)* One relay-to-relay step a forwarded envelope takes. Each hop is its own EXECUTE under the next relay's `relay-forward` grant, and decrements `ttl_hops`; one dispatch inside the inner envelope may cross many hops. — **Home:** RELAY §3.1. ***Definition owed.***
*Not to be confused with:* Not a dispatch: the inner request is dispatched once, at the destination.

*See also:* [next hop](#next-hop), [terminal hop](#terminal-hop), [ttl_hops](#ttlhops), [source route](#source-route)

<a id="host"></a>
### host

*Also:* hosting

*(EXTENSION-GROUP)* A member whose own machine runs one of the group's agents. The agent's keypair belongs to the group, not to the host; a host that stops cooperating is dealt with by revoking that agent's certificate and moving to a new host. — **Home:** GROUP §7.5. ***Definition owed.***
*Not to be confused with:* Not the owner of the group's authority: the hosted keypair acts for the group, and other members can stop trusting it.

*See also:* [agent](#agent), [compromise window](#compromise-window), [group](#group)

<a id="host-peer"></a>
### host peer

*Also:* dispatching host peer

*(EXTENSION-CONTINUATION)* The peer that stores a continuation and makes its deferred dispatch, signing it with its own key. A cross-peer `dispatch_capability` must therefore be granted to the host peer, not to the installer. — **Home:** CONTINUATION §4.2.
*Not to be confused with:* Not the installer: the installer sets the continuation up; the host peer is the one that authors its dispatch.

*See also:* [installer](#installer), [three slots](#three-slots), [wielder](#wielder), [servicing peer](#servicing-peer)

<a id="http"></a>
### http

*Also:* http profile, http transport profile, body framing

*(EXTENSION-NETWORK)* The live transport that carries the ordinary protocol over HTTP: each request is a POST whose body is a bare ECF envelope and whose response body is the response envelope, framed by HTTP alone. It is half-duplex, so delivery to a peer over http needs that peer to run an HTTP listener. — **Home:** NETWORK §6.5.2c.
*Not to be confused with:* Not a bridge to web content — the bytes are entity envelopes — and not http-poll, which is static fetch with no session.

*See also:* [http-poll](#http-poll), [duplex taxonomy](#duplex-taxonomy), [transport profile](#transport-profile)

<a id="http-poll"></a>
### http-poll

*Also:* `system/peer/transport/http-poll`, static publisher, http-poll routes

1. *(EXTENSION-NETWORK)* The static-HTTP transport profile: a publisher has put its tree and content on a static HTTP origin, typically a CDN-backed bucket, and consumers poll and fetch the bytes directly with HTTP GET and verify them by content hash. It has no session and carries no EXECUTE; the profile names separate URL prefixes for tree paths, content hashes and the signed manifest. — **Home:** NETWORK §6.5.3.
   *Not to be confused with:* Not the http profile, which carries live EXECUTE requests over POST; and not a bridge to web content: the bytes served are entity-encoded.

2. *(EXTENSION-NETWORK)* A publisher puts its tree and content on a plain HTTP origin such as a CDN, and consumers fetch with GET and verify every byte by its content hash. It has no session and carries no EXECUTE; fixed URL forms serve a path's bound hash, listings, content by hash and the signed manifest. — **Home:** NETWORK §6.5.3.
   *Not to be confused with:* Not long-polling a live server: 'poll' means a consumer re-fetching static files.

*See also:* [manifest](#manifest), [signed-root closure](#signed-root-closure), [mechanism A](#mechanism-a), [transport profile](#transport-profile)

<a id="i-section"></a>
## I

<a id="id-scope"></a>
### id-scope

*Also:* `system/capability/id-scope`, id-scope pattern

*(core)* The scope type for grant dimensions whose values are identifiers (operations, peers). Its patterns match the raw value literally, with only bare `*` and a trailing `/*` as wildcards, and never get path canonicalization. — **Home:** core §3.6.
*Not to be confused with:* Not a path pattern: no leading-`/` reading, no peer wildcard, no peer-relative qualification.

*See also:* [grant](#grant), [include / exclude](#include-exclude), [path-scope](#path-scope)

<a id="identifier"></a>
### identifier

*Also:* identifier peer, identifier function, identifier key, identifier cert

*(EXTENSION-IDENTITY)* The identity function, in the four-key shape only, of the peer whose key is the identity's handle to contacts; it is certified by the controller and signs the agent certs contacts rely on. In the three-key default the controller serves as the identifier. — **Home:** IDENTITY §4.2.
*Not to be confused with:* Not an identifier string or a peer-id: a function a peer holds.

*See also:* [handle](#handle), [four-key advanced](#four-key-advanced), [controller](#controller), [function](#function)

<a id="identify"></a>
### IDENTIFY

*(EXTENSION-DISCOVERY)* The step after a discovered peer's channel is admitted that establishes the peer's actual peer ID; the grant is then issued against that identity. The text names it but no extension defines it. — **Home:** DISCOVERY §2.2. ***Definition owed.***
*Not to be confused with:* Not a defined wire exchange: no operation of this name appears in the network or identity extension text.

*See also:* [authenticate](#authenticate), [peer ID](#peer-id)

<a id="identity"></a>
### identity

*Also:* self-rooted identity, identity key, identity graph, peer graph

1. *(core)* A peer's self-rooted identity: its keypair, named by the peer-id derived from the public key. Capability chains root at it. — **Home:** core §1.5a; core §1.5.
   *Not to be confused with:* Not an account or a person: one key, one identity.

2. *(EXTENSION-IDENTITY)* In the identity extension: a peer graph rooted at a quorum, in which certs confer functions (controller, agent, identifier, app-defined) on peers and lifecycle events maintain the cert tree. It gives a presence that is recognizable, recoverable and rotatable across keys and devices. — **Home:** IDENTITY §1.
   *Not to be confused with:* Not a user account or a single key: one identity spans several peers and keys. Without this extension each peer's keypair is its identity.

*See also:* [peer id](#peer-id), [identity entity](#identity-entity), [key_type](#keytype), [granter](#granter), [grantee](#grantee), [quorum](#quorum), [identity-cert](#identity-cert), [function](#function), [handle](#handle)

<a id="identity-collapse"></a>
### identity collapse

*Also:* collapse

*(core)* In the local or same-peer case, the three identity slots of a presented capability (root, grantee, in-chain granters) all hold the same peer. Reasoning only about this case hides two of the slots. — **Home:** core §5.2.

*See also:* [three slots](#three-slots), [cross-peer](#cross-peer), [conformance topology](#conformance-topology)

<a id="identity-entity"></a>
### identity entity

*(core)* The `system/peer` entity `{public_key, key_type}`. A reference to a peer's identity (a capability's granter or grantee, a signature's signer) is that entity's content hash, always authored under SHA-256. — **Home:** core §1.8; core §4.5a.

*See also:* [identity](#identity)

<a id="identity-stack"></a>
### identity stack

*Also:* identity-stack, group's identity stack

1. *(EXTENSION-GROUP)* The set of identity records a group has of its own — its quorum, controller's key, agents, optional identifier key and their attestations — stored under `system/group/{group_id}/identity/` in the identity extension's layout. — **Home:** GROUP §1. ***Definition owed.***
   *Not to be confused with:* Not a software stack of libraries.

2. *(EXTENSION-GROUP)* The layering of specifications from the core through the identity extension to the group extension. — **Home:** GROUP §1.4. ***Definition owed.***

*See also:* [group](#group), [identity](#identity), [quorum](#quorum), [agent](#agent)

<a id="identity-binding"></a>
### identity-binding

*Also:* `system/identity/identity-binding`, `peer-config.bindings`

*(EXTENSION-IDENTITY)* An inner record in a peer-config's bindings naming the handle cert and the agent cert this agent holds in one identity. Implementations store and round-trip it exactly but must not use it for runtime dispatch. — **Home:** IDENTITY §3.4. ***Definition owed.***
*Not to be confused with:* Not a binding in the core sense (a path bound to a content hash); and 'role' in its definition is not a role-extension role.

*See also:* [peer-config](#peer-config), [handle](#handle), [agent](#agent)

<a id="identity-bound"></a>
### identity-bound

*Also:* accept-set, single active value

*(core)* A negotiated field is identity-bound when it is tied to a fixed property of the peer's keypair. Such a field is an accept-set (what each side can verify); any other negotiated field is a single active value for the session. — **Home:** core §4.5.

*See also:* [hello](#hello), [key_type](#keytype), [home format](#home-format)

<a id="identity-cert"></a>
### identity-cert

*Also:* controller-cert, identifier-cert, agent cert

*(EXTENSION-IDENTITY)* The attestation kind that certifies a peer for a function under an identity: its attesting is the issuer (the quorum for a top-level controller, otherwise a controller or identifier), its attested the key certified, and it carries a function and a mode. It is valid only if its chain reaches the quorum. — **Home:** IDENTITY §4.2. ***Definition owed.***

*See also:* [cert](#cert), [function](#function), [mode](#mode), [handle-bearing](#handle-bearing), [chain walk](#chain-walk)

<a id="identity-context-attestation"></a>
### identity-context attestation

*Also:* identity-context kind

*(EXTENSION-IDENTITY)* A `system/attestation` entity whose `properties.kind` is one of the four kinds the identity extension owns (identity-cert, identity-rotation-handoff, identity-rotation-recovery, identity-retirement), plus identity's own rules over the universal revocation kind. — **Home:** IDENTITY §1. ***Definition owed.***

*See also:* [attestation](#attestation), [identity-cert](#identity-cert), [identity-retirement](#identity-retirement)

<a id="identity-resolved"></a>
### identity-resolved

*Also:* identity-resolved mode, identity-resolved resolver

*(EXTENSION-IDENTITY)* A signer-resolution mode the identity extension registers with the quorum extension: a quorum member named in this mode is an identity, referenced by its trusts_quorum hash and resolved to the peer hash of its live top-level controller, at as_of when given. It lets group quorums name identities rather than keys. — **Home:** IDENTITY §6.1. ***Definition owed.***
*Not to be confused with:* Not 'concrete' mode, in which members are pinned peer hashes.

*See also:* [signer-resolution mode](#signer-resolution-mode), [current signer set](#current-signer-set), [as_of](#asof), [controller](#controller)

<a id="identity-retirement"></a>
### identity-retirement

*Also:* retirement, retired cert

*(EXTENSION-IDENTITY)* The lifecycle statement, signed K-of-N by the quorum, that retires a cert without replacing it. It is applied only where the reader's own anchor for the target's identity is that quorum; the target then ends, and local controller capabilities for a retired controller are marked. — **Home:** IDENTITY §4.5. ***Definition owed.***
*Not to be confused with:* Not revoke_attestation, which removes a tree binding locally: a retirement is a signed, propagated change to the identity graph.

*See also:* [lifecycle event](#lifecycle-event), [ended](#ended), [cascade](#cascade)

<a id="identity-rotation-handoff"></a>
### identity-rotation-handoff

*Also:* handoff, graceful key roll, routine rotation

*(EXTENSION-IDENTITY)* The lifecycle statement for routine rotation while the old key is still available: the old and new keys both sign it, its attesting must be the target cert's attested, and the new key inherits the target's function. A handoff whose target has ended is not applied. — **Home:** IDENTITY §4.3. ***Definition owed.***

*See also:* [dual-sig](#dual-sig), [lifecycle event](#lifecycle-event), [ended](#ended), [handle](#handle)

<a id="identity-rotation-recovery"></a>
### identity-rotation-recovery

*Also:* rotation-recovery, compromise-recovery rotation

*(EXTENSION-IDENTITY)* The lifecycle statement, signed K-of-N by the quorum, that replaces a cert's key when the old key is unavailable or compromised. A reader applies it only under its own anchor; at a contact it must also verify against the cached quorum-publish (refused if none). The target then ends. — **Home:** IDENTITY §4.4. ***Definition owed.***
*Not to be confused with:* 'recovery' in the same extension also names the general recovery property and recovery_signal events, which are unrelated.

*See also:* [lifecycle event](#lifecycle-event), [contacts entry](#contacts-entry), [ended](#ended)

<a id="identitybindingchecker"></a>
### `IdentityBindingChecker`

*Also:* Layer 2 post-gate

*(EXTENSION-IDENTITY)* An optional Layer 2 check, applied after the capability verdict to capabilities whose grantee is a local identity, that may consult local identity-cert binding state. It must never change the Layer 1 verdict and must not be applied to a cross-peer dispatch capability. — **Home:** IDENTITY §12.3.
*Not to be confused with:* Not a validator of attestations, and not a way to revoke capabilities cross-peer.

*See also:* [layer](#layer), [identity-binding](#identity-binding)

<a id="identityhint"></a>
### `identity_hint`

*Also:* IdentityClaim, `system/discovery/identity-claim`

*(EXTENSION-DISCOVERY)* A discovery candidate's optional claim about who the observed peer is: absent means trust on first use; present, it is the hash of a `system/discovery/identity-claim` (peer-id, key type, hash type, public-key digest). After IDENTIFY the receiver builds the claim from the real result, and admission fails closed if the hashes differ. — **Home:** DISCOVERY §2.2.1. ***Definition owed.***
*Not to be confused with:* Not proof of identity: it is an advertised claim, checked only after the channel is up.

*See also:* [trust](#trust), [candidate](#candidate), [fail-closed](#fail-closed)

<a id="identityverifycert"></a>
### `identity_verify_cert`

*Also:* `identity_verify_link`

*(EXTENSION-IDENTITY)* The identity extension's verification of one identity attestation: structure, liveness, authority revocation, topology-appropriate signature (and a lifecycle event's anchor), confinement, then one chain walk to the quorum with every link checked once. At an operation every failure is one code. — **Home:** IDENTITY §3.6. ***Definition owed.***
*Not to be confused with:* Not capability chain verification: identity attestations are never routed through the capability chain verifier.

*See also:* [admissible](#admissible), [chain walk](#chain-walk), [controller confinement](#controller-confinement), [ended](#ended)

<a id="impure-frontier"></a>
### impure frontier

*Also:* impure-frontier preservation

*(EXTENSION-COMPUTE)* The sequence of impure operations an evaluation performs (tree reads and writes, dispatches, permission checks) together with the dependencies it registers. An alternate engine must not reorder, drop, repeat or add any of them. — **Home:** COMPUTE §11.2. ***Definition owed.***

*See also:* [impure operation](#impure-operation), [alternate engine](#alternate-engine), [dependency](#dependency)

<a id="impure-operation"></a>
### impure operation

*Also:* pure-functional handler

*(core)* An operation with effects beyond computing a result, such as a tree lookup, a handler dispatch or a store; each is checked against the handler's grant. A handler with an empty grant is pure-functional and every impure operation it tries fails. — **Home:** core §6.2; core §6.1. ***Definition owed.***

*See also:* [grant](#grant), [handler](#handler), [internal_scope](#internalscope)

<a id="in-service-of-the-caller-s-request"></a>
### in service of the caller's request

*Also:* serves a live caller's request

*(core)* An access a handler makes on a path the caller named (resource target, URI suffix, a params path) or one it derived within that request; such access is authorized by the caller's capability, not the handler's own grant alone. — **Home:** core §6.8.

*See also:* [grant](#grant), [handler](#handler)

<a id="in-chain-granters"></a>
### in-chain granters

*Also:* in-chain granter

*(core)* Every party that attenuated a capability along its chain, including one that minted it ahead of time for later use. — **Home:** core §5.2.

*See also:* [granter](#granter)

<a id="in-flight-representation"></a>
### in-flight representation

*Also:* in-flight, in-flight value, in-flight diagnostics

*(EXTENSION-COMPUTE)* The form a value has while evaluation is running, which each implementation chooses for itself; only the materialized form is normative. An error's `message`, `at` and `expression` exist only in-flight. — **Home:** COMPUTE §2.3.
*Not to be confused with:* Not data in transit on the network.

*See also:* [materialized](#materialized), [bare](#bare), [code-only](#code-only), [boundary](#boundary)

<a id="in-flight-write"></a>
### in-flight write

*Also:* in-flight writes

*(EXTENSION-REVISION)* A live-tree write under a versioned prefix that no version has captured yet; operations that apply a version must leave it in place. — **Home:** REVISION §4.4.4. ***Definition owed.***

*See also:* [version-transcription operation](#version-transcription-operation), [auto-version](#auto-version), [location index](#location-index)

<a id="in-process"></a>
### in-process

*Also:* dispatcher seam

*(EXTENSION-SUBSTITUTE)* A way of satisfying a conformance vector: against the implementation's own dispatcher, not over the wire, because no wire request can reach the behaviour. Substitute's chain vectors are in-process, each declared as an exclusion with an executed mutation showing the check can fail. — **Home:** SUBSTITUTE §9.1. ***Definition owed.***

*See also:* [satisfaction mode](#satisfaction-mode), [conformance vector](#conformance-vector)

<a id="in-process-dispatch"></a>
### in-process dispatch

*Also:* `dispatch_inprocess`, same-peer dispatch

*(EXTENSION-COMPUTE)* A compute/apply dispatch whose target handler is on the same peer. The evaluator and the target handler draw on one shared budget pool, so work the target does is charged to the caller's budget. — **Home:** COMPUTE §5.3.
*Not to be confused with:* Not a cross-peer dispatch: across the wire each peer enforces its own budget, and the sender's budget is not carried.

*See also:* [budget](#budget), [dispatch](#dispatch), [alternate engine](#alternate-engine)

<a id="inbox"></a>
### inbox

*Also:* inbox path, inbox handler, `system/inbox/`, inbox URI

*(EXTENSION-INBOX)* A path under `system/inbox/` to which asynchronous results and other messages are delivered by `receive`. Every such URI dispatches to the one inbox handler; with no continuation waiting there, a delivery stays stored, so the inbox is a persistent mailbox. No inbox accepts a delivery without a deliver token. — **Home:** INBOX §1.1. ***Definition owed.***
*Not to be confused with:* Not a message queue the inbox owner polls by default, and not a place anyone may write: deliveries need a deliver token.

*See also:* [receive](#receive), [delivery](#delivery), [write-ahead processing](#write-ahead-processing)

<a id="inbox-relay-declaration"></a>
### inbox-relay declaration

*Also:* `system/peer/inbox-relay`, inbox-relay

*(EXTENSION-RELAY)* A signed `system/peer/inbox-relay` entity in which a peer names where its messages are left when it is unreachable: a priority-ordered list of (relay, namespace), the inbox path a terminal relay delivers to, and how far ahead a carried request may expire. It is served by always-on holders, and a resolver verifies it against the peer id before use. — **Home:** RELAY §3.5.
*Not to be confused with:* Not an inbox: it says where the inbox is. The peer must also grant each listed relay `system/inbox:receive` on the declared path.

*See also:* [holder](#holder), [self-certifying](#self-certifying), [terminal hop](#terminal-hop), [carried admission](#carried-admission), [Mode S fallback](#mode-s-fallback), [`inbox_relay`](#inboxrelay)

<a id="inboxrelay"></a>
### `inbox_relay`

*Also:* inbox relay

1. *(EXTENSION-REGISTRY)* An optional field of a deployment's service advertisement naming a mailbox the deployment shares for offline delivery, under relay Mode S, by peer id and priority. Entries are tried in priority order, lowest first. A peer may adopt it; it is distinct from a peer's own inbox-relay declaration. — **Home:** REGISTRY §3b. ***Definition owed.***
   *Not to be confused with:* Not the inbox-relay declaration, which a peer publishes for itself.

2. *(EXTENSION-REGISTRY)* An optional service a deployment advertises: a shared store-and-forward mailbox for delivering to peers that are offline, identified by peer id and tried in priority order. — **Home:** REGISTRY §3b.0.
   *Not to be confused with:* Not a peer's own inbox relay record (`system/peer/inbox-relay`), which is per-peer.

*See also:* [data_relay](#datarelay), [inbox-relay declaration](#inbox-relay-declaration), [service advertisement](#service-advertisement)

<a id="include-exclude"></a>
### include / exclude

*Also:* include, exclude, grant exclude

*(NTS)* The two arrays of a scope: `include` patterns authorize access and `exclude` patterns carve exceptions out of `include`. Excludes apply per grant; an exclude the verifier cannot read makes the grant grant nothing rather than carve out nothing. — **Home:** core §3.6; NTS §9.8a. ***Definition owed.***

*See also:* [grant](#grant), [id-scope](#id-scope), [path-scope](#path-scope)

<a id="included"></a>
### included

*Also:* included map

*(core)* The envelope's map of supporting entities keyed by their content hash; references and signatures are resolved by looking there. It is outside the signed root, so every key must equal its entry's hash. — **Home:** core §1.1; core §3.1.
*Not to be confused with:* Not trusted because it arrived with the request: anyone who can add to it chooses what is found there.

*See also:* [envelope](#envelope), [hash](#hash), [signature](#signature)

<a id="includepayload"></a>
### `include_payload`

*Also:* lean notification, hash-only delivery

*(EXTENSION-SUBSCRIPTION)* A subscription option. When set, each notification's envelope carries the changed entity itself (the direct entity only, not what it references) in included, so the subscriber needs no follow-up get; absent or false, notifications carry hashes only. Setting it requires the caller's capability to cover get on the watched paths. — **Home:** SUBSCRIPTION §2.2, §2.3. ***Definition owed.***
*Not to be confused with:* Not a server policy: inclusion is decided by the subscription's flag alone. And holding subscribe alone does not grant reading content.

*See also:* [notification](#notification), [mirror recipe](#mirror-recipe), [subscribe](#subscribe), [serve bound](#serve-bound)

<a id="inclusion-proof"></a>
### inclusion proof

*(EXTENSION-TREE)* Evidence that one binding is in a snapshot: walking the SHA-256 bits of its key from the snapshot root, checking each node's hash on the way. Every binding has one; no proof exists for 'this is the whole set under a prefix'. — **Home:** TREE §3.7. ***Definition owed.***
*Not to be confused with:* Not a separate proof object on the wire: no proof type is defined; it is the walk itself.

*See also:* [math contract](#math-contract), [trie](#trie), [walk](#walk)

<a id="incompletewalk"></a>
### `incomplete_walk`

*Also:* `missing_hash`, `declared_by`, cut point

*(EXTENSION-TREE)* The failure a trie walk must return when a node it needed, which the parent declared, did not resolve. It carries the missing hash and the hash of the declaring node (the cut point), is answered 502 as the origin's fault, and is terminal, never retried. — **Home:** TREE §3.8.
*Not to be confused with:* Not not_found: not_found is the answer a node that did resolve gives; and not a transport failure, which is separately retryable.

*See also:* [walk](#walk), [not_found](#notfound), [origin](#origin)

<a id="independent-budget"></a>
### independent budget

*(EXTENSION-SUBSCRIPTION)* Each notification is delivered under its own budget (the subscription's notification_budget or the peer default) with a fresh ttl and visited list, never from the budget of the write that triggered it; only chain_id and cascade_depth are inherited. — **Home:** SUBSCRIPTION §4.5.

*See also:* [budget](#budget), [emission context](#emission-context), [subscription limits](#subscription-limits)

<a id="inheritance"></a>
### inheritance

*Also:* extends

*(core)* A type may name one parent with `extends`; there is no multiple inheritance. Constraints may only narrow, so an entity valid for a child type is valid for its parent. — **Home:** core §2.9; NTS §2.3.

*See also:* [generic type](#generic-type), [type definition](#type-definition)

<a id="initial-capability"></a>
### initial capability

*Also:* initial scope, initial capability grant

*(core)* The capability a peer receives when it authenticates: delivered in the response to `authenticate`, computed from the granting peer's floor plus its policy entry for that identity. — **Home:** core §4.4. ***Definition owed.***

*See also:* [handshake](#handshake), [grant](#grant), [capability](#capability)

<a id="initial-grant-convention"></a>
### initial grant convention

*(EXTENSION-ROLE)* Using a role definition as the template for the capability given to a connecting peer in the authenticate response, without writing an assignment, so no state accumulates for anonymous connections. — **Home:** ROLE §7.

*See also:* [initial grant policy](#initial-grant-policy)

<a id="initial-grant-policy"></a>
### initial grant policy

*Also:* `system/role/initial-grant-policy`, anonymous-allow, anonymous-deny, recognize-on-attestation, default role, `default_role`

*(EXTENSION-ROLE)* The deployment's rule, stored at `system/role/initial-grant-policy`, for what a peer with no prior recognition gets on first contact: `anonymous-allow` (a configured default role), `anonymous-deny` (nothing; the default), or `recognize-on-attestation` (a role chosen from a recognized identity attestation). — **Home:** ROLE §4.7.

*See also:* [role](#role), [exclusion](#exclusion), [initial capability](#initial-capability), [initial grant convention](#initial-grant-convention)

<a id="initiator-responder"></a>
### initiator / responder

*Also:* initiator, responder, responder's first frame, signaling role

1. *(core)* The two ends of a session: the initiator is the end that dialed, the responder the end that answered and sends `hello`. Once established the session is symmetric; which end dialed confers no authority. — **Home:** core §4.1; core §4.6. ***Definition owed.***
   *Not to be confused with:* Not client/server: either end may send requests and either may serve.

2. *(EXTENSION-SIGNALING)* After a punch, where both peers dialed: the initiator is the peer that offered connect-request and the responder the peer that answered with connect-response. These signaling roles fix the handshake role. — **Home:** SIGNALING §7.4.1.
   *Not to be confused with:* Not the end that dialed: after a punch both ends dialed.

*See also:* [hello](#hello), [handshake](#handshake), [session](#session), [handshake role](#handshake-role), [connect-request / connect-response](#connect-request-connect-response)

<a id="inline-expression-type"></a>
### inline expression type

*Also:* inline type, inline form

*(EXTENSION-COMPUTE)* One of the compute expression types that perform an operation directly instead of through compute/apply: arithmetic, compare, logic, field, construct, index, length and numeric-cast. Each must give the same result as the equivalent builtin applied through compute/apply. — **Home:** COMPUTE §2.2.

*See also:* [builtin](#builtin), [expression](#expression), [override prohibition](#override-prohibition)

<a id="inner-envelope"></a>
### inner envelope

*Also:* `envelope_inner`, inner payload

*(EXTENSION-RELAY)* The carried payload of a relay: a complete `system/envelope` (root and included map) authored and signed by the originator, addressed by the hash in `envelope_inner`. The relay holds it as opaque bytes; only the destination opens it. — **Home:** RELAY §9.

*See also:* [relay envelope](#relay-envelope), [envelope opacity](#envelope-opacity), [originator](#originator)

<a id="install"></a>
### install

*Also:* `handle_install`, `system/compute:install`, `system/continuation:install`, compute operation `system/compute:install`, installation

1. *(EXTENSION-COMPUTE)* The compute handler's operation that installs a subgraph for reactive evaluation, after auditing its expression graph against the caller's capability. — **Home:** COMPUTE §3.3. ***Definition owed.***

2. *(EXTENSION-CONTINUATION)* The continuation handler's operation that creates a forward or join continuation at the one concrete path named in the request's resource. It checks the embedded `dispatch_capability` (the writer check), retains its chain and signatures, and binds the entity. — **Home:** CONTINUATION §3.2. ***Definition owed.***
   *Not to be confused with:* Not installing software or an extension.

3. *(EXTENSION-COMPUTE)* It registers the expression at a tree path for reactive evaluation. It audits the expression graph against the caller's capability, records that capability as the installation grant, writes subgraph metadata and registers the dependencies. — **Home:** COMPUTE §3.3.
   *Not to be confused with:* Not installing software or registering a handler: the expression stays where it is, and installing makes it re-evaluate automatically when what it reads changes.

*See also:* [install audit](#install-audit), [installation grant](#installation-grant), [subgraph](#subgraph), [uninstall](#uninstall), [installer](#installer), [writer check](#writer-check)

<a id="install-audit"></a>
### install audit

*Also:* `audit_subgraph`, install-time audit, audit scope

*(EXTENSION-COMPUTE)* The walk `install` performs over the expression graph from the root expression, collecting its tree reads, handler dispatch targets, literal store paths and hash lookup targets, so each can be checked against the installer's capability before the subgraph is accepted. Hash references to non-compute entities are not followed. — **Home:** COMPUTE §3.3.
*Not to be confused with:* Not an audit log: nothing is recorded for later review; it is a pre-flight authorization check.

*See also:* [install](#install), [impure operation](#impure-operation), [dependency](#dependency), [authorization hint](#authorization-hint), [subgraph](#subgraph)

<a id="installation-grant"></a>
### installation grant

*Also:* `installation_grant`

*(EXTENSION-COMPUTE)* The caller's capability at the time a subgraph was installed, recorded by hash on the subgraph metadata. Reactive re-evaluation acts under it for every read, dispatch and result write, without the installer present; its validity is checked on each re-evaluation, and install keeps its whole chain. — **Home:** COMPUTE §7.2.
*Not to be confused with:* Not a new grant made at install time: it is the installer's own capability, kept and used later.

*See also:* [stored authority](#stored-authority), [install](#install), [subgraph](#subgraph), [reactive mode](#reactive-mode), [retention](#retention)

<a id="installer"></a>
### installer

*Also:* writer

*(EXTENSION-CONTINUATION)* The caller that sets a continuation up through `install`; its identity is the request's author, and it must appear as a granter in the `dispatch_capability`'s chain. Across peers it is usually not the host peer that later dispatches. — **Home:** CONTINUATION §4.2.

*See also:* [host peer](#host-peer), [writer check](#writer-check), [install](#install), [re-attenuation](#re-attenuation)

<a id="interface"></a>
### interface

*Also:* `system/handler/interface`, interface entity, handler interface

*(core)* A handler's external contract, stored at `system/handler/{pattern}` for discovery: its pattern, name and operations. It carries no security configuration. — **Home:** core §3.7.
*Not to be confused with:* Not a language interface or a network interface.

*See also:* [handler](#handler)

<a id="intermediate-version"></a>
### intermediate version

*Also:* auto-version intermediate

*(EXTENSION-REVISION)* A single-parent version auto-version makes for each write while a multi-path operation (merge, checkout, cherry-pick, revert) applies its bindings; the chain ends in a version with the same root as the operation's own version. — **Home:** REVISION §6.1.

*See also:* [auto-version](#auto-version), [merge](#merge), [checkout](#checkout), [head](#head)

<a id="internal"></a>
### internal

*Also:* internal mode, internal tier, `internal/cert/`

*(EXTENSION-IDENTITY)* The default publication mode and audience tier: the cert is stored under system/identity/internal/cert/ and is exposed only to the identity's own agents, never to contacts. Sub-controller and identifier certs are always internal. — **Home:** IDENTITY §4.2a. ***Definition owed.***
*Not to be confused with:* Not 'implementation-internal': internal certs are protocol entities, read by the identity's own agents.

*See also:* [mode](#mode), [audience](#audience), [canonical storage path](#canonical-storage-path)

<a id="internalscope"></a>
### `internal_scope`

*(core)* The field of a handler manifest declaring what the handler needs for itself (such as configuration paths and type definitions). It bounds every impure operation the handler performs and is part of its grant scope. — **Home:** core §6.8; core §3.7.

*See also:* [grant](#grant), [handler](#handler), [impure operation](#impure-operation), [max_scope](#maxscope)

<a id="invariant-pointer"></a>
### invariant pointer

*Also:* invariant pointer pattern

*(core)* The path where a signature is stored and looked for: `/{signer peer_id}/system/signature/{hex of the signed entity's content hash}`. It decides where, never what a signature means; nothing there is permanent. — **Home:** core §3.5.
*Not to be confused with:* Not an immutable slot: what sits at it is governed like any other path.

*See also:* [signature](#signature), [keep](#keep), [held](#held)

<a id="ir"></a>
### IR

*Also:* intermediate representation, IR node family

*(EXTENSION-COMPUTE)* The compute expression entities themselves, taken as the program an engine runs. Because the IR is content-addressed, any engine evaluates the same stored expressions, and engines are compared only at the materialized boundary. — **Home:** COMPUTE §11. ***Definition owed.***
*Not to be confused with:* Not a compiler's private intermediate form: the IR is the stored, transferable expression entities.

*See also:* [expression](#expression), [alternate engine](#alternate-engine), [materialized boundary](#materialized-boundary), [lowering](#lowering)

<a id="iserror"></a>
### `is_error`

*Also:* kind-based predicate

*(EXTENSION-COMPUTE)* The predicate the evaluator uses after every sub-evaluation to decide whether to short-circuit. It is true exactly when the value is a compute/error, including an error that was itself evaluated successfully, such as a literal or a stored error read back. — **Home:** COMPUTE §4.1.
*Not to be confused with:* Not 'evaluation failed', and not EXTENSION-CONTINUATION's is_error, which tests an HTTP status of 400 or more.

*See also:* [short-circuit](#short-circuit), [kind](#kind), [value type](#value-type)

<a id="isexcluded"></a>
### `is_excluded`

*(EXTENSION-ROLE)* The one shared helper that answers whether a peer is excluded in a context: a single tree read of `system/role/{context}/excluded/{peer_id_hex}`. Every derivation path, including startup-time, calls it before minting. — **Home:** ROLE §6.2.

*See also:* [exclusion](#exclusion), [three-layer exclusion model](#three-layer-exclusion-model)

<a id="issuance-record"></a>
### issuance record

*(core)* The binding `system/capability/issued/{hex(h)}` → `h` by which a peer holds that it signed root `h`. Every presentable root the local key signs is recorded before it leaves the peer, and root trust honors a root only while its record is held, checked as its own step after revocation. A record is not authority and never un-revokes; a peer may drop one at any time, which refuses every presentation of those bytes without revoking anything. — **Home:** core §5.1, §5.5.

*Not to be confused with:* a revocation marker, which is the only revocation authority. Losing a record narrows what a peer honors; losing a marker would widen it.

*See also:* [admission](#admission)

<a id="issuer"></a>
### issuer

*Also:* `issuer_signature`, `issuer_attestation`

*(EXTENSION-REGISTRY)* The authority that signs a binding of an issued kind, such as a registry peer or a DNS authority. Its signature over the binding's content hash travels with the binding and is kept at its own invariant pointer; the receiver verifies it against the issuer's key. — **Home:** REGISTRY §3. ***Definition owed.***

*See also:* [binding](#binding), [issuer policy](#issuer-policy), [invariant pointer](#invariant-pointer), [signature](#signature)

<a id="issuer-policy"></a>
### issuer policy

*Also:* issuer-policy, `system/registry/issuer-policy`, `name_constraints`

*(EXTENSION-REGISTRY)* A live registry's own stored configuration for what it will sign. Its mode is open (first come, first served), allowlist (only listed peer-ids), manual (requests queue for the operator) or domain-control (not yet usable); it may restrict names with `name_constraints` and bounds lifetimes. — **Home:** REGISTRY §6a.9.1.

*See also:* [admission](#admission), [live](#live), [max_ttl](#maxttl), [manual](#manual), [curated registration](#curated-registration)

<a id="j-section"></a>
## J

<a id="join"></a>
### join

*(EXTENSION-CONTINUATION)* A transform op that joins the listed string fields with a separator into one field. — **Home:** CONTINUATION §2.2. ***Definition owed.***

*See also:* [transform](#transform), [join continuation](#join-continuation)

<a id="join-continuation"></a>
### join continuation

*Also:* `system/continuation/join`, fan-in, expected, received

*(EXTENSION-CONTINUATION)* An entity that collects results arriving at its child paths, one per named slot in `expected`, into `received`, and dispatches once every slot is filled. A standing join then resets for the next round. — **Home:** CONTINUATION §2.3. ***Definition owed.***
*Not to be confused with:* Not a database join.

*See also:* [join](#join), [slot](#slot), [round](#round), [completion policy](#completion-policy), [forward continuation](#forward-continuation)

<a id="k-section"></a>
## K

<a id="k"></a>
### K

1. *(EXTENSION-SUBSCRIPTION)* The largest number of direct subscribers a peer accepts per watched prefix (the value of max_subscribers_per_prefix); it is the fan-out of a dissemination tree. Each peer sets its own. — **Home:** SUBSCRIPTION §8.6.

2. *(EXTENSION-SUBSCRIPTION)* The number of shards (worker pools) a delivery implementation spreads subscriptions across; an implementation tuning value, not a protocol value. — **Home:** SUBSCRIPTION §5.2. ***Definition owed.***

*See also:* [bounded fan-out](#bounded-fan-out), [dissemination tree](#dissemination-tree), [per-subscription ordering](#per-subscription-ordering)

<a id="k-of-n-node"></a>
### K-of-N node

*(EXTENSION-QUORUM)* A signer roster with a threshold, as a `system/quorum` entity, plus the validation primitive that checks K-of-N signatures on any entity. — **Home:** QUORUM §1. ***Definition owed.***
*Not to be confused with:* Not a consensus protocol among peers (no voting rounds or leader); it is a signature threshold checked on an entity.

*See also:* [quorum](#quorum)

<a id="keep"></a>
### keep

*Also:* kept signature

*(core)* The signature handler's operation that stores a signature at its invariant pointer, storing nothing that does not verify. A kept signature lasts as long as its target is held, and no operation removes it at the keeper's request. — **Home:** core §6.2.

*See also:* [held](#held), [invariant pointer](#invariant-pointer), [signature](#signature)

<a id="keep-both"></a>
### keep-both

*Also:* KeepBoth, `additional_bindings`, `.keep-both-`

*(EXTENSION-REVISION)* A merge strategy for concurrent edits: after the field merge, it shows one edit at the path (by `keep_both_order`, else the smallest content hash) and binds each other edit beside it at `{stem}.keep-both-{hex8}{ext}`. The copies are a [display](#display), in the version, ended when the conflict closes. — **Home:** REVISION §2.2, §2.3.
*Not to be confused with:* Not usable when one side is a deletion, and not a valid deletion_resolution.

*See also:* [conflict](#conflict), [delete-vs-edit conflict](#delete-vs-edit-conflict), [merge](#merge)

<a id="keepalive"></a>
### keepalive

*Also:* keepalive loop, keepalive-config, `interval_ms`, `timeout_ms`, `max_missed`

*(EXTENSION-NETWORK)* The extension's liveness check: on an established full-duplex connection each end runs a loop that, when the connection has been idle, sends a ping and counts misses; after max_missed misses the peer is demoted to suspect. It works above the transport, so it catches a counterpart that has stalled without closing. — **Home:** NETWORK §5.
*Not to be confused with:* Not TCP or WebSocket keepalive, which only show the socket is open; this one shows the other end's dispatch is running.

*See also:* [adaptive pinging](#adaptive-pinging), [detection bound](#detection-bound), [client-style initiator](#client-style-initiator), [ping](#ping)

<a id="keeper"></a>
### keeper

*(EXTENSION-GROUP)* Whatever on the receiving side of a sync obtains a synced statement's entitled signers' signatures and stores them with the signature handler's `keep`, before the statement is bound where readers see it. — **Home:** GROUP §4.2. ***Definition owed.***

*See also:* [keep](#keep), [entitled signers](#entitled-signers), [statement](#statement), [retention](#retention)

<a id="kernel"></a>
### kernel

*(EXTENSION-ROLE)* A component this system does not have: nothing below the extensions rejects writes on content grounds. `system/tree` is an extension, and capabilities are the only enforcement on raw tree writes. — **Home:** ROLE §1.3a.2. ***Definition owed.***
*Not to be confused with:* Not an operating-system kernel or a privileged core that validates every write: the term names something the design deliberately lacks.

*See also:* [capability discipline](#capability-discipline), [core](#core)

<a id="keytype"></a>
### `key_type`

1. *(core)* The signature algorithm of a peer's identity key (e.g. ed25519), carried two ways: as a varint code at the front of a peer-id and as a lowercase string in the `system/peer` entity. The two are one mapping. — **Home:** core §1.5. ***Definition owed.***

2. *(NTS)* In a field specification, the type of a map's keys; defaults to `primitive/string`. — **Home:** NTS §4.2; core §2.2. ***Definition owed.***

*See also:* [identity](#identity), [peer id](#peer-id), [hash](#hash), [identity-bound](#identity-bound)

<a id="kind"></a>
### kind

*Also:* `kind_of`

1. *(EXTENSION-COMPUTE)* Of a scope binding: the explicit tag saying whether it holds an entity, by content hash (`entity`), or an inline primitive or record value (`value`). Field, index and length read an entity through its data and a record directly, chosen by this tag. — **Home:** COMPUTE §2.3.
   *Not to be confused with:* Not an entity's type, and not attestation's properties.kind.

2. *(EXTENSION-COMPUTE)* Of an evaluated value: which sort of thing it is at run time (entity, closure, error, primitive or record). Materialization encodes a value by its kind, and is_error tests whether the kind is compute/error. — **Home:** COMPUTE §2.3. ***Definition owed.***

*See also:* [scope](#scope), [is_error](#iserror), [materialized](#materialized), [value type](#value-type)

<a id="l-section"></a>
## L

<a id="l0-l1"></a>
### L0 / L1

*Also:* L0, L1, L1+

1. *(core)* L0 is the peer's own pre-capability write authority, used only at start-up to write its seed entries (owner capability, seed policy); everything after start-up is L1, dispatch under capabilities. — **Home:** core §6.9a.0. ***Definition owed.***
   *Not to be confused with:* Not the §6.7 security layers 0/1 nor type conformance Levels 0/1, and not L0 and L1 of the system's stack (*layer*, sense 4), which are the algorithm library and the core protocol.

2. *(EXTENSION-ROLE)* In the role extension: direct tree access by code that holds the peer object, with no role, exclusion or capability check, available for the peer's whole lifetime. The peer process is the trust boundary; role and exclusion are L1 concerns. — **Home:** ROLE §4.5.

*See also:* [bootstrap](#bootstrap), [layer](#layer), [level](#level), [startup-time derivation](#startup-time-derivation), [peer-owner](#peer-owner), [peer-owner capability](#peer-owner-capability)

<a id="lap"></a>
### lap

*Also:* stale lap, stale-lap amplification

*(EXTENSION-SUBSCRIPTION)* One delivery of a change travelling around a mirror topology. A stale lap carries an old previous hash and reaches a peer that has already moved on; the mirror recipe's conditional put makes it fail. Applying stale laps unconditionally rewrites peers backwards and multiplies writes (stale-lap amplification). — **Home:** SUBSCRIPTION §6.3. ***Definition owed.***

*See also:* [mirror recipe](#mirror-recipe), [convergent mirroring](#convergent-mirroring)

<a id="lastseen"></a>
### `last_seen`

*(EXTENSION-NETWORK)* An optional field of a peer's status record. It is written only at a status transition and means 'last heard as of this transition'; per-ping freshness is kept inside the implementation, not in the tree. — **Home:** NETWORK §5.4.1.
*Not to be confused with:* Not a heartbeat timestamp refreshed on every message.

*See also:* [connected / suspect / disconnected](#connected-suspect-disconnected), [freshness](#freshness)

<a id="layer"></a>
### layer

*Also:* Layer 1, Layer 2

1. *(core)* In verdicts: Layer 1 is the cap-chain verdict (signatures, linkage, attenuation, caveats, time, revocation), which must agree across peers; Layer 2 is local policy, any further gate a peer applies and free to differ. — **Home:** core §5.10.
   *Not to be confused with:* Not network layers: Layer 1 is not the physical layer.

2. *(core)* In the security-layer table: 0 wire (envelope structure), session, 1 capability (handler, operation, peer, resource), 2 handler (params and path-level checks). — **Home:** core §6.7. ***Definition owed.***

3. *(EXTENSION-REGISTRY)* In live registration, the two proof layers: layer 1, that the request is signed by the peer-id being named; layer 2, that this requester may have this name under the issuer policy. — **Home:** REGISTRY §6a.9.1.
   *Not to be confused with:* Not the core verdict layers or security layers.

4. *(SYSTEM-ARCHITECTURE)* A position in the system's dependency stack: L_native platform bootstrap, L0 algorithm library, L1 core protocol, L2 composition, L2.5 system extensions, L3 and L4 the SDK, L5 applications and bridge extensions. Each depends on what is below it and on nothing above it. This is the sense the bare word carries. — **Home:** SYSTEM-ARCHITECTURE §2.
   *Not to be confused with:* Not a module, package or crate inside one implementation, and not a dependency rank between them; those are the language's terms. Not the L0 / L1 authority modes, whose numbers collide with this stack's.

*See also:* [level](#level), [L0 / L1](#l0-l1), [capability](#capability), [admission](#admission), [issuer policy](#issuer-policy)

<a id="layout"></a>
### layout

*(NTS)* On a type that extends `primitive/bytes`, the ordered field names giving the order in which they are concatenated into one byte string. — **Home:** NTS §4.1. ***Definition owed.***

*See also:* [type definition](#type-definition)

<a id="leaf"></a>
### leaf

*Also:* leaf capability

1. *(core)* The last capability in a chain, the one presented with a request. Its grantee must resolve to the identity using it; the chain's root is at the other end. — **Home:** core §1.4; core §5.2. ***Definition owed.***

2. *(EXTENSION-CONTENT)* In a content path: the last segment, which is the hex of a hash — the descriptor's own entity hash in a descriptor path, and the content hash in every Hash Tree Presence path. — **Home:** CONTENT §5.3; CONTENT §6.4.2.

*See also:* [link](#link), [grantee](#grantee), [granter](#granter), [capability](#capability), [anchor](#anchor), [Hash Tree Presence](#hash-tree-presence)

<a id="length-first-map-key-ordering"></a>
### length-first map key ordering

*Also:* length-first

*(core)* The ECF rule for map keys: sort by encoded byte length, then bytewise; this is RFC 8949 §4.2.3, not §4.2.1. — **Home:** core §1.3; CBOR §4.1.
*Not to be confused with:* Not RFC 8949 §4.2.1 'core deterministic' ordering, which sorts bytewise with no length precedence.

*See also:* [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="level"></a>
### level

*Also:* Level 0, Level 1, Level 2, Level 2+, Level-2 authority

*(core)* In authorization: Level 1 is the dispatch gate, the handler's grant; Level 2 is the caller's capability, checked by path checks inside the handler step. — **Home:** core §1.4; core §6.5. ***Definition owed.***

*See also:* [layer](#layer), [L0 / L1](#l0-l1), [grant](#grant), [type conformance level](#type-conformance-level)

<a id="lifecycle-event"></a>
### lifecycle event

*Also:* lifecycle kinds, `identity_lifecycle_kinds`

*(EXTENSION-IDENTITY)* A statement that maintains the cert tree by acting on an existing cert named by its target_cert: an identity-rotation-handoff, an identity-rotation-recovery or an identity-retirement. A revocation is not a lifecycle kind, though it is stored in its target's tier as they are. — **Home:** IDENTITY §3.6.
*Not to be confused with:* Not a tree-change event or an emitted event.

*See also:* [identity-rotation-handoff](#identity-rotation-handoff), [identity-rotation-recovery](#identity-rotation-recovery), [identity-retirement](#identity-retirement), [cert](#cert)

<a id="link"></a>
### link

*Also:* chain link, issuing link

1. *(core)* One capability within a delegation chain, from root to leaf. Every link is verified and checked for revocation, and each link's grantee must resolve. — **Home:** core §5.1; core §5.5. ***Definition owed.***
   *Not to be confused with:* Not a hyperlink or a network link.

2. *(EXTENSION-IDENTITY)* In the identity extension: one attestation in the chain walked from a cert back to its quorum. Every link after the starting cert gets every check of `identity_verify_cert` except the walk, and a link that fails one fails the chain. — **Home:** IDENTITY §3.6. ***Definition owed.***
   *Not to be confused with:* Not a capability in a delegation chain: an identity link is a signed attestation, and identity chains are never verified as capability chains.

3. *(EXTENSION-TREE)* Of a trie node: an entry holding the hash of a sub-node, created when a bucket overflows; told apart from a bucket by its CBOR major type (byte string). — **Home:** TREE §3.1.
   *Not to be confused with:* Not a delegation-chain link.

*See also:* [leaf](#leaf), [capability](#capability), [grantee](#grantee), [revocation](#revocation), [verified once](#verified-once), [top-level](#top-level), [three parallel mechanisms](#three-parallel-mechanisms), [trie](#trie), [bucket](#bucket)

<a id="linkability-leak"></a>
### linkability leak

*(EXTENSION-SIGNALING)* On the unwrapped surface, which runs without TLS, an on-path observer sees the rendezvous key; in pair mode an observer who can guess a pair can confirm those two peers are meeting. A metadata leak, not a content leak. — **Home:** SIGNALING §8.5.

*See also:* [pair](#pair), [unwrapped surface](#unwrapped-surface), [rendezvous](#rendezvous)

<a id="listener"></a>
### listener

*Also:* listening socket, non-listening, non-listening client

*(EXTENSION-NETWORK)* A peer's open socket accepting inbound connections at an address it publishes. A peer with a listener can be dialed; a non-listening peer (a browser, a command-line client) can be reached only down a connection it holds open, by negotiation, or by polling. — **Home:** NETWORK §6.5.1b. ***Definition owed.***

*See also:* [dialable](#dialable), [held](#held), [duplex taxonomy](#duplex-taxonomy), [browser peer](#browser-peer)

<a id="listing"></a>
### listing

*Also:* `has_children`, `system/tree/listing`, listing-entry, tree listing

1. *(core)* The result of a tree get on a path ending in `/` (or the empty path): one level of entries under that prefix, each mapping a name to the hash bound there (if any) and whether child paths exist below it. — **Home:** core §3.9. ***Definition owed.***

2. *(NTS)* The entries under a path prefix, requested over EXECUTE by a trailing-slash path. — **Home:** NTS §10.9.2.

*See also:* [tree](#tree), [path](#path), [pattern](#pattern), [capability](#capability), [listing filter](#listing-filter)

<a id="listing-filter"></a>
### listing filter

*Also:* `filter_listing`

*(core)* The rule that whenever a handler returns a multi-entry result whose entries are tree paths (a tree listing, a domain listing, any bulk enumerator), each entry is checked individually against the caller's authority and denied entries are omitted. Counts and pagination apply to the filtered set, so a caller cannot learn of entries outside its scope. — **Home:** core §6.3.
*Not to be confused with:* Not a directory listing of everything stored: entries the caller may not see are removed before counting and paging.

*See also:* [listing](#listing), [DENY](#deny)

<a id="live"></a>
### live

*Also:* live caller's request, live tree, live location index, not live, live controller, live transport, live peer, live session

1. *(core)* Of a caller's request: the access is in service of a request a caller actually made, which selects the caller's capability (under the handler's serve bound) as the authority; a capability that merely propagated along a chain for attribution does not make an access live. — **Home:** core §6.8. ***Definition owed.***
   *Not to be confused with:* Not 'currently connected': the test is whose request the access serves.

2. *(NTS)* Of the tree: the current bindings of the location index, as opposed to bindings recorded inside a version's trie; deletion markers are never bound in it. — **Home:** NTS §4.9. ***Definition owed.***

3. *(EXTENSION-IDENTITY)* Of an identity attestation: bound in the location index and passing the attestation extension's liveness predicates. An expired attestation is not live, and a cert a recovery or retirement has ended is not returned as live. — **Home:** IDENTITY §5.4.
   *Not to be confused with:* Not the core's 'live' of a caller's request or of the tree's current bindings alone.

4. *(EXTENSION-NETWORK)* Of a transport, profile or peer: carrying a session over which requests travel as they are made, as opposed to store-and-forward (async) or static files (http-poll). A live profile requires the session's nonce exchange. — **Home:** NETWORK §6.5.1. ***Definition owed.***

5. *(EXTENSION-REGISTRY)* Of a registry: running the registration handler so publishers can request bindings over the protocol, as opposed to a curated registry that only signs what its operator chooses. — **Home:** REGISTRY §6a.9.

6. *(EXTENSION-RELAY)* Of a Mode S store entry: not yet expired, its `expires_at` later than the relay's current time. Only live entries surface on a poll, whether or not expired ones have been physically reclaimed. — **Home:** RELAY §4.2. ***Definition owed.***

*See also:* [serve bound](#serve-bound), [on its own behalf](#on-its-own-behalf), [location index](#location-index), [temporal validity](#temporal-validity), [ended](#ended), [binding](#binding), [freshness](#freshness), [http-poll](#http-poll), [transport profile](#transport-profile), [curated registration](#curated-registration)

<a id="live-establishment-seam"></a>
### live-establishment seam

*Also:* `establish_live`, traversal escalation, what the live-establishment seam returns

1. *(EXTENSION-NETWORK)* The slot in outbound dispatch where an installed traversal extension can open a live connection to a peer with no dialable profile, by NAT hole punch or WebRTC. Consulted after profile dialing and before store-and-forward, it returns a connection, which joins the pool, not a delivered result; with nothing registered it returns null. — **Home:** NETWORK §10.3. ***Definition owed.***

2. *(EXTENSION-NETWORK)* Whatever handle the host already uses for a live transport. The extension deliberately leaves it undefined. — **Home:** NETWORK §10.3.

*See also:* [dispatch-fallback seam](#dispatch-fallback-seam), [dispatch ladder](#dispatch-ladder), [connectivity check](#connectivity-check), [bounded third-party load per peer](#bounded-third-party-load-per-peer), [consultation frequency bound](#consultation-frequency-bound)

<a id="liveness-slice"></a>
### liveness slice

*(EXTENSION-NETWORK)* The minimal, independently conformant part of the extension — writing a peer's status on establishment, transport error and keepalive miss, plus the keepalive loop — on which maintain-peer's automation is meant to be built. — **Home:** NETWORK §12.1.1. ***Definition owed.***

*See also:* [liveness view](#liveness-view), [keepalive](#keepalive), [maintain-peer](#maintain-peer)

<a id="liveness-view"></a>
### liveness view

*(EXTENSION-NETWORK)* A peer's own status record of whether a counterpart is answering. It is distinct from keeping a NAT mapping open, which writes no status. — **Home:** NETWORK §5.0. ***Definition owed.***

*See also:* [liveness slice](#liveness-slice), [keepalive](#keepalive), [connected / suspect / disconnected](#connected-suspect-disconnected)

<a id="load-bearing"></a>
### load-bearing

*Also:* load-bearing entity type

1. *(core)* Of an entity type: one whose data carries content that affects later runtime behaviour (capability references, dispatch targets, state-machine fields, scoped grants); such entities should be created through the owning handler's operation, not raw tree put. — **Home:** core §6.3.

2. *(CBOR)* The text refers to 'the five load-bearing invariants' and names entity fidelity (byte preservation on receive and forward) as one of them; the five are not listed in the landed text. — **Home:** CBOR §5.4. ***Definition owed.***

*See also:* [entity fidelity](#entity-fidelity), [handler](#handler)

<a id="lobby"></a>
### lobby

*Also:* `lobby:default`, `lobby_constant`

*(EXTENSION-SIGNALING)* The rendezvous key mode whose input is a fixed well-known constant, lobby:default unless the pool advertises another, so anyone on the same service at the same time meets. It is public. — **Home:** SIGNALING §3.2. ***Definition owed.***

*See also:* [mode](#mode), [pair](#pair), [tag](#tag), [secret](#secret), [rendezvous](#rendezvous)

<a id="local-remote"></a>
### local / remote

*Also:* base, local, remote, under deterministic merge order

1. *(EXTENSION-REVISION)* In a merge a person asks for: the local side's writes are those reachable from the local head and not the remote's, and the remote side's the other way round. — **Home:** REVISION §5.1.

2. *(EXTENSION-REVISION)* In a peer's own handler request: `local` is the frontier entity whose floor-format hash is lower, `remote` the other. — **Home:** REVISION §5.1, §5.3.

3. *(EXTENSION-REVISION)* *Retired in REVISION 4.0.* Sides ordered by version hash. — **Home:** REVISION §3.3.

*See also:* [deterministic](#deterministic), [caller-perspective](#caller-perspective), [common ancestor](#common-ancestor), [cherry-pick](#cherry-pick), [revert](#revert)

<a id="local-identity"></a>
### local identity

*(EXTENSION-IDENTITY)* A grantee whose identity binding this peer tracks in its own identity tree: an agent or sub-controller of this peer's identity. The identity binding check applies only to capabilities granted to one. — **Home:** IDENTITY §12.3.
*Not to be confused with:* Not 'an identity' in the quorum-rooted sense: here it names a grantee key. Not a remote peer: a cross-peer dispatch capability's grantee is never checked this way.

*See also:* [IdentityBindingChecker](#identitybindingchecker), [agent](#agent), [sub-controller](#sub-controller)

<a id="local-peer"></a>
### local peer

*Also:* `local_peer_id`, local-peer entity, `system/peer/self`

1. *(core)* The peer whose rules are being applied: it holds the private key for its own namespace and is the authority for the data under it; peer-relative paths resolve to its namespace. — **Home:** core §1.4. ***Definition owed.***
   *Not to be confused with:* Not 'on this machine' or 'loopback': it is the peer evaluating the rule.

2. *(core)* The local peer's own `system/peer` entity, which should be bound at `system/peer/self`. — **Home:** core §3.13. ***Definition owed.***

*See also:* [local view](#local-view), [local tree](#local-tree), [namespace](#namespace), [peer](#peer), [path](#path)

<a id="local-tree"></a>
### local tree

*(core)* The peer's own storage; the peer can write any path in it, including under other peers' namespaces, without that making the data authoritative. — **Home:** core §1.4. ***Definition owed.***

*See also:* [local peer](#local-peer)

<a id="local-view"></a>
### local view

*(core)* What one peer holds of the universal entity tree: complete, authoritative data for its own namespace and cached, possibly stale data for other peers' namespaces. — **Home:** core §1.4.

*See also:* [local peer](#local-peer), [view](#view)

<a id="local-name"></a>
### local-name

*Also:* petname, local-name backend, local-name store, local-name-config

1. *(EXTENSION-REGISTRY)* A name a user assigns to a peer identity for their own use. It has no global meaning, is never synced or published, and needs no signature, because the user is its trust source. — **Home:** REGISTRY §6.1.
   *Not to be confused with:* Not a hostname or local DNS name.

2. *(EXTENSION-REGISTRY)* The backend that resolves local-names from the peer's own store, with no network and no signatures; also the `binding.kind` and `backend_kind` value naming it. — **Home:** REGISTRY §6.

*See also:* [binding](#binding), [backend](#backend), [binding kind](#binding-kind)

<a id="location-index"></a>
### location index

*Also:* live location index, entity tree

*(core)* The mutable mapping from absolute path to content hash; together with the content store it makes up the tree a peer stores. — **Home:** core §1.7. ***Definition owed.***
*Not to be confused with:* Not a filesystem directory: a path can both be bound and be a prefix of other paths.

*See also:* [tree](#tree), [content store](#content-store), [path](#path)

<a id="location-independent"></a>
### location-independent

*Also:* cross-prefix import

*(EXTENSION-REVISION)* Said of a version entry: it holds no prefix, author, time or message, so the same content at different places in the tree shares versions and history; the prefix appears only in the head pointer's path. — **Home:** REVISION §2.1.

*See also:* [head](#head), [commit](#commit)

<a id="log"></a>
### log

*Also:* `revision/log`, `start_at`

*(EXTENSION-REVISION)* The read-only revision operation that lists a prefix's versions newest first, starting at the head, or at an inclusive start_at version, and walking toward older ones. — **Home:** REVISION §4.4.2. ***Definition owed.***
*Not to be confused with:* start_at is inclusive and walks older; fetch's since is exclusive and walks newer. log does not accept since.

*See also:* [fetch](#fetch), [head](#head)

<a id="lookup"></a>
### lookup

*Also:* find

*(EXTENSION-REGISTRY)* Given a name, finding the peer it refers to: what the registry does. It is distinct from finding which peers exist at all, which is discovery's job. — **Home:** REGISTRY header.

*See also:* [discovery](#discovery), [binding](#binding)

<a id="lookup-token"></a>
### lookup token

*Also:* authored content

*(EXTENSION-SIGNALING)* A value two independent parties must each reproduce byte for byte to find each other, such as the rendezvous key. Unlike authored content it does not follow the deriving peer's home format: its digest format is pinned to the SHA-256 floor. — **Home:** SIGNALING §3.1.

*See also:* [rendezvous](#rendezvous), [home format](#home-format), [derive-to-meet](#derive-to-meet)

<a id="loopback-blindness-class"></a>
### loopback blindness class

*Also:* loopback-invisible, loopback-blind

*(EXTENSION-SIGNALING)* The class of requirements a loopback or in-process test cannot check: with no NAT in the path every packet arrives anyway, so a peer violating any mapping-dependent rule passes. Loopback-green speaks to choreography, never to traversal. — **Home:** SIGNALING §11.5.1.

*See also:* [mapping](#mapping), [substrate](#substrate), [single-impl-invisible](#single-impl-invisible), [validation gate](#validation-gate)

<a id="lossless-parse"></a>
### lossless parse

*Also:* parsed representation

*(CBOR)* A decoded representation that keeps every byte of meaning, unknown content included, at every nesting level, so re-encoding it reproduces the received entity; one of the two ways the fidelity rule can be met. — **Home:** CBOR §5.4.

*See also:* [entity fidelity](#entity-fidelity), [open type](#open-type), [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="lost"></a>
### lost

*Also:* lost-error marker, lost marker

*(EXTENSION-CONTINUATION)* The kind of chain-error marker bound on the sending side: a chain dispatch was attempted but its outcome never got back to the step that originated it, such as a downstream error response, a failed `on_error` delivery or a merge assembly fault. — **Home:** CONTINUATION §3.10.

*See also:* [chain-error marker](#chain-error-marker), [rejected (marker kind)](#rejected-marker-kind), [mirror-pointer pattern](#mirror-pointer-pattern)

<a id="lowering"></a>
### lowering

*Also:* lowering contract, lowering pass, lowering target

*(EXTENSION-COMPUTE)* Translating compute IR into another execution form, such as a compiled or fused handler. A compiled backend is bound by a lowering contract, whose rules this document names (source-IR preservation, deopt fallback, fusion unit, memoization soundness) without stating them; no lowering may turn a map or fold into assoc. — **Home:** COMPUTE §11.4. ***Definition owed.***

*See also:* [IR](#ir), [alternate engine](#alternate-engine), [memoization](#memoization)

<a id="lowest-numbered-failing-step"></a>
### lowest-numbered failing step

*Also:* step order, numbered order

*(core)* When an input fails more than one numbered step of a check, the responder emits the code of the lowest-numbered step that fails. The internal order of work is free; only the emitted status and code are fixed. — **Home:** core §4.6.
*Not to be confused with:* Not an execution order: an implementation may run the checks in any sequence, as long as the reported failure is the lowest-numbered one.

*See also:* [authenticate](#authenticate), [error code](#error-code)

<a id="lww"></a>
### lww

*Also:* last-write-wins, `lww_resolve`

*(EXTENSION-REVISION)* A merge strategy name the merge config accepts but that must not resolve anything: versions carry no timestamps and no comparison basis is specified, so a conflict under lww stays open. — **Home:** REVISION §2.3.
*Not to be confused with:* Not a working last-write-wins.

*See also:* [conflict](#conflict), [merge](#merge), [manual](#manual)

<a id="m-section"></a>
## M

<a id="maintain-peer"></a>
### maintain-peer

*Also:* maintained peer, `maintained_peers`

*(EXTENSION-NETWORK)* The network handler's operation that sets up and keeps a relationship with a peer: it connects if needed, records status, subscribes to the peer's status, and installs continuations that reconnect with backoff and restore subscriptions after reconnection. Its reconnect continuation re-enters maintain-peer; release-peer ends the relationship. — **Home:** NETWORK §4.1. ***Definition owed.***

*See also:* [continuation graph](#continuation-graph), [backoff](#backoff), [release-peer](#release-peer)

<a id="major-type"></a>
### major type

*Also:* additional information, initial byte

*(CBOR)* The 3-bit kind in a CBOR item's first byte (unsigned integer, negative integer, byte string, text string, array, map, tag, simple/float); the other 5 bits are additional information. — **Home:** CBOR §3.1.

*See also:* [ECF (Entity Canonical Form)](#ecf-entity-canonical-form), [minimal encoding](#minimal-encoding)

<a id="malformed"></a>
### malformed

*Also:* malformed request, malformed message, malformed token

1. *(core)* Of a frame or request: one the responder cannot act on as a request; refused `400 invalid_request`. It is distinguished from bytes that decode but are not canonical (`non_canonical_ecf`) and from canonical bytes whose hash claim is false (`hash_mismatch`). — **Home:** core §4.7.

2. *(core)* Of a transport message: an unknown type, a `CLOSE` with a body or not on a frame boundary, or anything after `CLOSE`; it ends the session with no byte sent. — **Home:** core §4.0.

3. *(core)* Of a capability token: a time field (`expires_at`, `not_before`, `created_at`) not representable as an unsigned integer; it is refused and never read as absent. — **Home:** core §5.6.

*See also:* [non-canonical ECF](#non-canonical-ecf), [error code](#error-code), [capability](#capability)

<a id="managed-namespace"></a>
### managed namespace

*Also:* handler-managed paths, handler's own managed namespace

*(core)* The paths a handler writes on its own account — covered by its grant but not by the caller's request (metadata, state, infrastructure); its own grant authorizes those writes. — **Home:** core §6.8.

*See also:* [on its own behalf](#on-its-own-behalf), [grant](#grant), [namespace](#namespace), [handler-owned namespace](#handler-owned-namespace)

<a id="manifest"></a>
### manifest

*Also:* `system/handler/manifest`, handler manifest, signed manifest, `manifest_url_prefix`

1. *(core)* The registration input a caller passes to `system/handler:register`: the handler's pattern, operations and security configuration. It is a request parameter, not a stored entity. — **Home:** core §3.7.
   *Not to be confused with:* Not a stored package metadata file: what is stored is the handler entity built from it.

2. *(EXTENSION-CONTENT)* Of content: the blob, which lists the hashes of the chunks that make up the content, in order. — **Home:** CONTENT §2.1.
   *Not to be confused with:* Not the handler manifest given at registration.

3. *(EXTENSION-NETWORK)* In http-poll: the publisher's signed root (its published-root entity), served at the profile's manifest URL, where nothing else may be served. It is mutable and must not be cached as immutable. — **Home:** NETWORK §6.5.3.
   *Not to be confused with:* Not a handler manifest (the core sense) and not a package file list.

*See also:* [handler](#handler), [max_scope](#maxscope), [pattern](#pattern), [operation](#operation), [blob](#blob), [chunk](#chunk), [http-poll](#http-poll), [signed root](#signed-root), [signed-root closure](#signed-root-closure)

<a id="manual"></a>
### manual

1. *(EXTENSION-REVISION)* A merge strategy that leaves every concurrent edit open as a conflict, even where the field merge would resolve it. — **Home:** REVISION §2.3, §5.1.

2. *(EXTENSION-REGISTRY)* An issuer-policy mode in which registration requests queue as `pending_review` and the operator approves them out of band. — **Home:** REGISTRY §6a.9.1. ***Definition owed.***
   *Not to be confused with:* Not manual commit mode in the revision extension.

*See also:* [conflict](#conflict), [merge](#merge), [issuer policy](#issuer-policy), [manual commit mode](#manual-commit-mode)

<a id="manual-commit-mode"></a>
### manual commit mode

*(EXTENSION-REVISION)* Auto-version off, so versions are made only by explicit commit and checkout is a plain working-copy switch. — **Home:** REVISION §4.4.12.

*See also:* [manual](#manual), [auto-version](#auto-version), [commit](#commit), [checkout](#checkout)

<a id="mapof"></a>
### `map_of`

*(NTS)* The field-spec form for a map: each value matches the nested field-spec, and keys are strings unless `key_type` names another concrete primitive. — **Home:** NTS §4.2.

*See also:* [field-spec](#field-spec), [type](#type)

<a id="mapping"></a>
### mapping

*Also:* NAT mapping, mapping-dependent

*(EXTENSION-SIGNALING)* The public address and port a NAT assigns to an outbound flow from one local socket; only an outbound packet creates it, and it belongs to the socket that sent it. A requirement whose effect depends on the mapping cannot be verified on loopback. — **Home:** SIGNALING §7.1. ***Definition owed.***
*Not to be confused with:* Not a data-structure map.

*See also:* [candidate](#candidate), [loopback blindness class](#loopback-blindness-class), [simultaneous open](#simultaneous-open), [NAT type](#nat-type)

<a id="masking"></a>
### masking

*Also:* existence-hiding

*(core)* An option by which a peer answers `404 handler_not_found` instead of `403 capability_denied` for an authorization-denied dispatch to a path the caller is not authorized to know exists. — **Home:** core §6.7.

*See also:* [dispatch](#dispatch), [error code](#error-code)

<a id="matchesscope"></a>
### `matches_scope`

*Also:* `patterns_overlap`

1. *(core)* `matches_scope`: the check of one grant dimension — true when the value is included by the scope and not excluded by it; path dimensions canonicalize both sides first. — **Home:** core §5.2. ***Definition owed.***

2. *(core)* The path matcher over two canonical (absolute) paths — exact match, subtree `prefix/*`, peer wildcard `/*/rest`; `NEVER_MATCH` matches nothing. — **Home:** core §5.4. ***Definition owed.***
   *Not to be confused with:* Not glob or regex: only the listed forms exist, and id-scope dimensions are matched literally, not by this function.

*See also:* [path-scope](#path-scope), [NEVER_MATCH](#nevermatch), [include / exclude](#include-exclude)

<a id="matching-grant"></a>
### matching grant

*Also:* matching grant entry, `ctx.matching_grant`

*(EXTENSION-QUERY)* The grant entry that authorized a request at dispatch. The query handler reads its `constraints` and `allowances`, so an implementation must give the handler that entry or let it redo the grant matching. — **Home:** QUERY §5.2. ***Definition owed.***

*See also:* [query grant constraints](#query-grant-constraints), [scope](#scope), [grant](#grant)

<a id="materialized"></a>
### materialized

*Also:* materialized entity, materialized form, materialize, materialization

1. *(NTS)* Of an entity: the form `{type, data, content_hash}` an entity takes once a hash has been resolved into a slot; a field typed `core/entity` requires it. — **Home:** NTS §8.1.
   *Not to be confused with:* Not a database materialized view or cache.

2. *(core)* Of a seed or owner capability: created and stored by the peer at peer-init, without a wire exchange. — **Home:** core §6.9a. ***Definition owed.***

3. *(EXTENSION-COMPUTE)* Of a compute value: turned from the evaluator's private in-flight form into a normal bare entity where it leaves compute — stored to the tree, returned from a handler, passed as a compute/apply argument or sent on the wire. A compute/error materializes as its code alone, and only where it is written. — **Home:** COMPUTE §2.3.
   *Not to be confused with:* Not a database's materialized view.

*See also:* [entity](#entity), [params](#params), [seed capability](#seed-capability), [materialized boundary](#materialized-boundary), [in-flight representation](#in-flight-representation), [kind](#kind), [bare](#bare)

<a id="materialized-boundary"></a>
### materialized boundary

*Also:* materialization crossing, terminal outcome

*(EXTENSION-COMPUTE)* Every point where a compute value crosses to the rest of the system (stored to the tree or a result path, returned from a handler, passed as a `compute/apply` argument, sent on the wire, including a closure's subtree sent to another peer), plus the terminal outcome, a value or a resource-limit error, with the point where it fires. Its bytes are fixed and are what conformance compares across implementations and engines; nothing is compared at intermediate steps or in the content store. — **Home:** COMPUTE §11.1.
*Not to be confused with:* Not only the peer-to-peer wire: values stored or returned on the same peer also cross this boundary.

*See also:* [boundary](#boundary), [materialized](#materialized), [alternate engine](#alternate-engine), [reference evaluator](#reference-evaluator), [resource-limit](#resource-limit)

<a id="materialized-boundary-equivalence"></a>
### materialized-boundary equivalence

*Also:* boundary equivalence

*(EXTENSION-COMPUTE)* The one rule an alternate engine must meet: for the same IR and inputs it produces byte-identical bytes and content hashes at every compute-to-non-compute crossing, and the same terminal outcome at the same logical point. Equivalence is not required at intermediate steps or in content-store contents. — **Home:** COMPUTE §11.1.
*Not to be confused with:* Not observational equivalence of the whole run: an engine may leave fewer entities in the content store and still be equivalent.

*See also:* [alternate engine](#alternate-engine), [boundary](#boundary), [admission](#admission), [impure frontier](#impure-frontier), [demand](#demand), [evaluate() step](#evaluate-step)

<a id="math-contract"></a>
### math contract

*Also:* prefix-bounded subset commitment

*(EXTENSION-TREE)* What the trie proves by its hashes alone, as opposed to what rests on who signed or sent it. It proves each binding's inclusion and that equal binding sets give equal roots, but not that a set under a prefix is complete. — **Home:** TREE §3.7.

*See also:* [inclusion proof](#inclusion-proof), [subtree-hash by reconstruction](#subtree-hash-by-reconstruction), [hash-keyed routing](#hash-keyed-routing)

<a id="maximum-convergence-delay"></a>
### maximum convergence delay

*(EXTENSION-NETWORK)* The longest a publisher that advertises a signed pointer may take, after a change under its published prefix, to republish its signed root: 30 seconds. It may advertise a shorter value and may coalesce changes into one republish. — **Home:** NETWORK §6.5.6.
*Not to be confused with:* A ceiling, not a floor or a polling interval.

*See also:* [signed-root closure](#signed-root-closure), [signed root](#signed-root), [http-poll](#http-poll)

<a id="maxscope"></a>
### `max_scope`

*Also:* serve bound

1. *(NTS)* A handler's serve bound: how far a caller may direct the handler, whatever the caller's capability. It is a ceiling intersected with the principal's capability, never an authority; absent, the handler's own grant is the bound. — **Home:** NTS §10.3.
   *Not to be confused with:* Not a grant: declaring it confers nothing.

2. *(core)* The limit on how many links chain verification collects before validating; 64 by default. — **Home:** core §5.5. ***Definition owed.***
   *Not to be confused with:* Not `max_delegation_depth` (a caveat in the token) or `chain_depth`.

3. *(EXTENSION-HISTORY)* In a history configuration: how many transitions per path the peer undertakes to retain. It is a floor on what is kept, not a ceiling: older transitions may remain, and their absence proves nothing. — **Home:** HISTORY §3.3.
   *Not to be confused with:* Not the core max_depth (chain verification limit), and not a truncation length.

*See also:* [serve bound](#serve-bound), [manifest](#manifest)

<a id="maxstoragebytes"></a>
### `max_storage_bytes`

*Also:* storage_full

*(EXTENSION-RELAY)* The advertised bound on what a Mode S relay persists, summed relay-wide: the stored byte length of each entry plus its inner envelope, counted once per distinct content hash. A put that would exceed it is refused with `storage_full`; an accepted entry is never evicted to make room. — **Home:** RELAY §8.2.
*Not to be confused with:* Not a wire or bandwidth limit: framing and transport overhead are not counted.

*See also:* [retention ceiling](#retention-ceiling)

<a id="maxttl"></a>
### `max_ttl`

*Also:* clamp, default_ttl, hints.max_ttl, issuer side, issuer-side max_ttl, resolver ceiling

1. *(EXTENSION-REGISTRY)* The issuer-side ceiling in a registry's issuer policy: the longest lifetime the registry will issue. A policy that can approve requests must set it, `default_ttl` (used when a request names none) must not exceed it, and a request above it is clamped to it rather than refused. — **Home:** REGISTRY §6a.9.2. ***Definition owed.***

2. *(EXTENSION-REGISTRY)* On a live registry's issuer policy: the longest lifetime the registry will issue. It is required on any policy that can reach approve, `default_ttl` must not exceed it, and a request asking for more is clamped to it rather than refused. — **Home:** REGISTRY §6a.9.1; REGISTRY §6a.9.2.
   *Not to be confused with:* Not the resolver's ceiling: an issuer-side limit does not protect a consumer from that issuer.

3. *(EXTENSION-REGISTRY)* On a resolver-chain entry, as `hints.max_ttl`: the resolver's ceiling on how long it honors that backend's answers. A longer binding lifetime is clamped to it without changing the binding, and a value of 0 counts as undeclared. — **Home:** REGISTRY §6a.9.2.
   *Not to be confused with:* Not set per peer: it is per chain entry, and a pin is outside it.

*See also:* [issuer policy](#issuer-policy), [hints](#hints)

<a id="mechanism-a"></a>
### Mechanism A

*Also:* HTTP-as-storage-transport

*(EXTENSION-NETWORK)* HTTP used as a storage transport: the bytes served are already entity-encoded, and the consumer fetches them directly and accepts them only if they hash to the content hash it asked for. It needs no manifest, and the HTTP host only stores bytes. — **Home:** NETWORK §6.5.3; SUBSTITUTE §7.1.
*Not to be confused with:* Not an HTTP bridge or HTTP API: no handler runs and no capability is checked; it fetches the protocol's own content, and the content hash is the only thing trusted.

*See also:* [Mechanism B](#mechanism-b), [transport profile](#transport-profile), [trust anchor](#trust-anchor), [content hash](#content-hash)

<a id="mechanism-b"></a>
### Mechanism B

*Also:* HTTP-as-foreign-substrate

1. *(EXTENSION-NETWORK)* Fetching foreign content (HTML, JSON, arbitrary bytes) and wrapping it as an entity, which is the HTTP bridge's job and not the transport-profile path. — **Home:** NETWORK §6.5.3; SUBSTITUTE header.
   *Not to be confused with:* Not Mechanism A: it wraps foreign web content rather than fetching the protocol's own hashed content.

2. *(EXTENSION-SUBSTITUTE)* In the substitute extension's HTTP convention: an optional signed snapshot manifest published on top of Mechanism A, giving path-to-hash lookup. — **Home:** SUBSTITUTE §7.2.

*See also:* [Mechanism A](#mechanism-a), [snapshot manifest](#snapshot-manifest)

<a id="member"></a>
### member

*Also:* members, member entry, system/group/member, member_peer_id, add_member

1. *(core)* A key of the EXECUTE's `data` (or of an entity's data) with a declared type. — **Home:** core §5.2. ***Definition owed.***

2. *(EXTENSION-GROUP)* Of a group: an identity that belongs to the group, recorded by a member entry signed by the group's quorum at `system/group/{group_id}/members/{member}/`. The member entry carries the member's primary role and is the membership record; removing it removes the member. — **Home:** GROUP §7.2.
   *Not to be confused with:* Not the core sense (a typed key of a request's data).

*See also:* [member types](#member-types), [EXECUTE](#execute), [primary role](#primary-role), [remove_member](#removemember), [cascading membership](#cascading-membership), [group](#group)

<a id="member-types"></a>
### member types

*(core)* The first verification step, which checks every member §3.2 declares against its declared type, through every type that declaration names; a failure is `400 invalid_request` before any authority is judged. — **Home:** core §5.2.

*See also:* [member](#member)

<a id="member-of-group-addressing"></a>
### member-of-group addressing

*(EXTENSION-GROUP)* A name such as `alice@acme.example` that resolves, through the registry, to a member's identity together with the member entry proving membership of the named group. — **Home:** GROUP §7.3.

*See also:* [registry](#registry), [member](#member), [federation](#federation)

<a id="memoization"></a>
### memoization

*Also:* memo table, scope hash

*(EXTENSION-COMPUTE)* Reusing the result of a pure expression already evaluated. The memo key must be the expression hash together with the hash of the scope it was evaluated in, and expressions that read the tree must never be memoized. — **Home:** COMPUTE §4.6.
*Not to be confused with:* Not keyed on the expression alone: the same expression in two scopes can give two results.

*See also:* [pure](#pure), [scope](#scope), [observable operation budget](#observable-operation-budget)

<a id="merge"></a>
### merge

*Also:* dry_run, handle_merge, merge-request, no-overwrite, prefix placement, source-wins, system/group:merge, system/tree:merge

1. *(EXTENSION-GROUP)* The group lifecycle operation, signed by both groups' quorums, that folds one group into another: members move to the target, a rotation handoff points the source's contacts at the target's handle, the source's agent certificates are revoked, and the source is archived. — **Home:** GROUP §6.5.
   *Not to be confused with:* Not a merge of histories or data trees.

2. *(EXTENSION-REVISION)* The revision operation that brings another version into a prefix: if the local head is behind it fast-forwards; otherwise it goes in by the [sync merge](#sync-merge), which decides nothing, and applies the result to the tree. With a per-call value it is a merge a person asks for, whose decisions are writes. — **Home:** REVISION §3.6, §4.4.4, §5.1.
   *Not to be confused with:* Not the tree extension's `merge`, which only applies incoming trie content to the local tree and knows nothing of versions.

3. *(EXTENSION-TREE)* Applying a snapshot's bindings into a target tree, placing them under a chosen prefix and handling conflicts by strategy: `no-overwrite` (default), `source-wins` or `target-wins`. It only adds or updates bindings, never removes them, and fails as a whole if any target path is denied. — **Home:** TREE §5.
   *Not to be confused with:* Not a three-way version merge: it compares a snapshot with the live tree, with no common ancestor.

*See also:* [dissolve](#dissolve), [split](#split), [snapshot](#snapshot), [diff](#diff), [conflict entity](#conflict-entity), [merge version](#merge-version), [merge strategy](#merge-strategy), [merge configuration](#merge-configuration), [merge resolution cascade](#merge-resolution-cascade), [`merge_order`](#mergeorder)

<a id="merge-configuration"></a>
### merge configuration

*Also:* merge-config, system/revision/merge-config, per-path merge config, per-type merge config

*(EXTENSION-REVISION)* A `system/revision/merge-config` entity choosing a merge strategy either for paths matching a pattern (per-path) or for an entity type (per-type). Merge configuration is global to the peer, not tied to a prefix, is written only through the `merge-config` operation, and decides only in the peer's own resolution, never in a sync merge. — **Home:** REVISION §2.3, §5.1.
*Not to be confused with:* Not scoped to one prefix: a pattern matches trie-relative paths under every versioned prefix, so a broad wildcard such as `*` changes conflict handling for the whole peer.

*See also:* [merge strategy](#merge-strategy), [merge resolution cascade](#merge-resolution-cascade), [pattern](#pattern)

<a id="merge-resolution-cascade"></a>
### merge resolution cascade

*Also:* pattern_specificity

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* Its successor: a sync merge reads the rule record in its state, else the default; a peer's own resolution reads per-type, then the most specific per-path configuration. Specificity ranks exact over subtree prefix over trailing literal over match-all; ties go by pattern, then configuration name. — **Home:** REVISION §5.1.
*Not to be confused with:* Not the emit cascade of tree-write consumers, and not first-match-wins over whichever configuration is listed first.

*See also:* [merge strategy](#merge-strategy), [merge configuration](#merge-configuration), [conflict entity](#conflict-entity), [cascade](#cascade)

<a id="merge-strategy"></a>
### merge strategy

*Also:* strategy, built-in strategies

*(EXTENSION-REVISION)* The rule applied to an open [frontier](#frontier). The built-in names are `three-way`, `source-wins`, `target-wins`, `lww`, `keep-both` and `manual`, and `handler` delegates to a custom merge handler named in a separate `handler` field; `lww` is accepted but always leaves the conflict open, and `source-wins` and `target-wins` decide only in a merge a person asks for. — **Home:** REVISION §2.3, §5.1.
*Not to be confused with:* `field-level` is the name of the algorithm the `three-way` strategy runs, not a strategy that can be configured.

*See also:* [merge](#merge), [custom merge handler](#custom-merge-handler), [merge configuration](#merge-configuration), [conflict entity](#conflict-entity)

<a id="merge-version"></a>
### merge version

*Also:* V_merge, multi-parent version, N-way merge

*(EXTENSION-REVISION)* A version entry with two or more parents. Only the merge operation produces one; auto-versioning never does. Marked `derived: true` it is a sync merge, which writes nothing; unmarked, a merge a person asked for, whose decisions are writes. — **Home:** REVISION §2.1.
*Not to be confused with:* Not a git merge commit with a meaningful first parent: parents are sorted by hash and carry no order, so cherry-pick and revert of a merge version must name the parent.

*See also:* [merge](#merge), [fast-forward](#fast-forward)

<a id="mergeorder"></a>
### `merge_order`

*Also:* merge order, merge side ordering, normalize_merge_sides

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* A former per-prefix setting for which side of a merge was 'local'. A config carrying it is not refused, and the member is not read. — **Home:** REVISION §4.4.17 (V4).

*See also:* [caller-perspective](#caller-perspective), [oscillation](#oscillation), [merge strategy](#merge-strategy)

<a id="meta-resolver"></a>
### meta-resolver

*Also:* meta_resolve

*(EXTENSION-REGISTRY)* The resolution step that runs a name through all installed backends: pins first, then the dispatch filter, then eligible backends in priority order, returning the first validated result or `chain_exhausted`. — **Home:** REGISTRY §2.2; REGISTRY §4.1.

*See also:* [backend](#backend), [eligibility](#eligibility), [chain_exhausted](#chainexhausted)

<a id="meta-type"></a>
### meta-type

*Also:* meta-types, system/type

*(NTS)* A type that defines the structure of type definitions. There are two; one of them, `system/type`, is the type of every type definition, including its own. — **Home:** NTS §4; NTS §4.1.

*See also:* [type](#type), [field-spec](#field-spec)

<a id="mindefined"></a>
### MIN_DEFINED

*(core)* The minimum taken over only the values that are defined (absent ones are skipped); used to set a minted capability's `expires_at`, which is null when none is defined. — **Home:** core §5.6.
*Not to be confused with:* Not a plain minimum: an absent value means 'no limit' and is not treated as zero.

*See also:* [mint](#mint), [attenuation](#attenuation)

<a id="minimal-encoding"></a>
### minimal encoding

*Also:* minimal integer encoding, minimal varint, one encoding

1. *(core)* For a format-code varint, the encoder emits the shortest encoding and a decoder refuses any other. — **Home:** core §7.3.

2. *(CBOR)* In ECF, an integer (and a length) encodes in the fewest bytes possible. — **Home:** CBOR §4.1.

*See also:* [ECF (Entity Canonical Form)](#ecf-entity-canonical-form), [varint](#varint), [malformed](#malformed)

<a id="mint"></a>
### mint

*Also:* minting, minted, minting peer, mint at a caller's request, minted error, value-form error

1. *(core)* To create and sign a new capability or other grant of authority; the text names `configure`, `request` and `delegate` as mint sites and the handshake as minting initial tokens. — **Home:** core §3.6. ***Definition owed.***
   *Not to be confused with:* Not currency or NFT minting.

2. *(core)* To mint at a caller's request: whenever a peer creates or signs authority because a caller asked, the result is attenuated from the caller's presented capability in scope and time, and it records that capability as `minted_under`. — **Home:** core §6.2.

3. *(EXTENSION-COMPUTE)* Of a compute error: produced by a failing operation during this evaluation, as opposed to a value-form error that arrived as a value (a literal, or a stored error read back). No rule may treat the two differently. — **Home:** COMPUTE §3.5.
   *Not to be confused with:* Not minting a capability.

*See also:* [capability](#capability), [minted_under](#mintedunder), [attenuation](#attenuation), [MIN_DEFINED](#mindefined)

<a id="minted-and-delivered-ledger"></a>
### minted-and-delivered ledger

*(EXTENSION-SIGNALING)* The minter's own record of the reciprocal capabilities it authored and delivered, keyed at least by the capability's content hash. Both chain verification and the revocation check resolve a reciprocal capability from it, because it was never put in the content store. — **Home:** SIGNALING §6.5.

*See also:* [reciprocal grant](#reciprocal-grant), [content store](#content-store), [revocation](#revocation)

<a id="mintedcapability"></a>
### `minted_capability`

*Also:* minted cap, connection-handshake cap, handshake cap

*(EXTENSION-NETWORK)* The connection-handshake capability this peer issued to the remote, recorded in the session state entity so it can be revoked or reused. In a pair of peers, one peer's minted_capability is the same capability as the other's held_capability. — **Home:** NETWORK §6.6.
*Not to be confused with:* Not a capability for sending deliveries back to the remote; that is the per-delivery deliver_token.

*See also:* [session state entity](#session-state-entity), [mint](#mint)

<a id="mintedunder"></a>
### `minted_under`

*(core)* The content hash of the presented capability a grant was minted under at a caller's request; readers check that link's validity and revocation, it is not a chain link, and a presented chain carrying it is refused. — **Home:** core §6.2.
*Not to be confused with:* Not a `parent`: it is not walked as a delegation link.

*See also:* [mint](#mint), [parent](#parent), [revocation](#revocation)

<a id="mirror"></a>
### mirror

*Also:* mirroring peer, mirror path, mirror topology

*(EXTENSION-SUBSCRIPTION)* A peer that reproduces another peer's subtree by subscribing to it and applying each reported change to its own mirror path. — **Home:** SUBSCRIPTION §6.3.
*Not to be confused with:* Not a pulled read-only replica: changes are pushed per path and applied by conditional put.

*See also:* [mirror recipe](#mirror-recipe), [convergent mirroring](#convergent-mirroring), [include_payload](#includepayload)

<a id="mirror-recipe"></a>
### mirror recipe

*Also:* CAS pins, CAS-put chain, recipe

*(EXTENSION-SUBSCRIPTION)* How a receiver applies each notification to its mirror path: take the entity from the notification's included map and put it with expected_hash set to the notification's previous hash (the zero hash for a create; entity absent for a remove), so a stale update fails instead of rolling the path back. — **Home:** SUBSCRIPTION §2.2.

*See also:* [mirror](#mirror), [include_payload](#includepayload), [lap](#lap), [convergent mirroring](#convergent-mirroring)

<a id="mirror-pointer-pattern"></a>
### mirror-pointer pattern

*Also:* cap-rejection mirror, rejected_marker, rejected_marker_hash

*(EXTENSION-CONTINUATION)* When a receiver binds a rejected marker, it should return that marker's hash in the error response; the sender then binds a matching lost marker that records the same hash, so the pair can be followed from either peer. — **Home:** CONTINUATION §3.10.4.

*See also:* [rejected (marker kind)](#rejected-marker-kind), [chain-error marker](#chain-error-marker)

<a id="miss-keepalive"></a>
### miss (keepalive)

*Also:* missed, missed pongs, max_missed, keepalive-miss

*(EXTENSION-NETWORK)* A keepalive ping that got no answer: no correlated response arrived within timeout_ms, or the connection failed under the request. Any correlated response, whatever its status (including a 501 from a core-only end), is an answer and not a miss. — **Home:** NETWORK §5.0.
*Not to be confused with:* Not an error response: a refusal or a 501 counts as an answer.

*See also:* [ping](#ping), [keepalive](#keepalive), [suspect](#suspect), [reason](#reason)

<a id="miss-hook"></a>
### miss-hook

*Also:* local miss, substitute-consultation hook, pending-check → substitute-consult → 404

*(EXTENSION-SUBSTITUTE)* The point in a content `get` where, on a local miss, the substitute chain is consulted before the miss is returned — but only after the pending check: if the bytes are already on their way from an in-flight sync, the answer is `503 blob_pending_sync` and the chain is not consulted. — **Home:** SUBSTITUTE §5.

*See also:* [chain](#chain), [consult-cap](#consult-cap)

<a id="missing-content-response"></a>
### `missing` (content response)

*Also:* found, pending

*(EXTENSION-CONTENT)* The list in a content response of requested hashes the server did not return: not in its content store, or left out because they did not fit the frame budget or the server is under load. The requester treats it as 'retry later'; it cannot tell absence from deferral unless the server also lists the hash in the optional `pending` sidecar. — **Home:** CONTENT §6.2; CONTENT §7.4.

*See also:* [system/content:get](#system-content-get), [frame budget](#frame-budget), [sync-state visibility](#sync-state-visibility), [partial-sync condition](#partial-sync-condition)

<a id="mode"></a>
### mode

*Also:* properties.mode, canonical(mode_input), mode tag

1. *(EXTENSION-IDENTITY)* The `properties.mode` of an identity cert: `internal`, `public`, `per-relationship` or `embedded`. It selects the cert's storage path; who can read it, how it syncs and whether it is handle-bearing follow from that path and the cert's kind and function. Required on every identity cert. — **Home:** IDENTITY §4.2.
   *Not to be confused with:* Not an access mode or a permission setting: it picks a path, and the path decides the audience.

2. *(EXTENSION-IDENTITY)* In the result of `identity_topology_for`: which signature topology a statement needs, `k-of-n`, `single` or `dual`. — **Home:** IDENTITY §3.6. ***Definition owed.***

3. *(EXTENSION-SIGNALING)* How two peers agree on a rendezvous key: pair, tag, secret or lobby. Each mode only picks the input to the one key derivation, so the service is blind to modes. — **Home:** SIGNALING §3.
   *Not to be confused with:* Not RELAY's Mode-C / Mode-S / Mode-F, an unrelated vocabulary in the same document.

*See also:* [publication mode](#publication-mode), [signature topology](#signature-topology), [signer-resolution mode](#signer-resolution-mode), [relay mode](#relay-mode), [pair](#pair), [lobby](#lobby), [rendezvous](#rendezvous)

<a id="mode-s-fallback"></a>
### Mode S fallback

*Also:* store fallback, queued-fallback, fallback inbox, default convention, store-and-forward, holding relay, home relay

*(EXTENSION-RELAY)* What a forwarding relay does when the destination has no live session: it stores the message as a Mode S entry (at the destination's declared inbox relay, or by default at namespace = the destination's peer id on itself) and answers `queued-fallback`; the destination polls for it on reconnect. It runs under the forwarder's `relay-forward` grant, and if no store target exists the relay answers `no_inbox_relay`. — **Home:** RELAY §6.2.1.
*Not to be confused with:* Not a retry on refusal: a hop refused for lack of capability is not unreachable, and the fallback does not fire.

*See also:* [inbox-relay declaration](#inbox-relay-declaration), [relay-side capability](#relay-side-capability), [self-poll default grant](#self-poll-default-grant), [store-entry](#store-entry)

<a id="most-live-wins"></a>
### most-live wins

*Also:* precedence

*(EXTENSION-NETWORK)* The precedence the outbound dispatcher applies when a target matches several reachability classes: an active connection first, then dialing a listener, then a held socket, then the store-and-forward fallback, then the outbound queue. — **Home:** NETWORK §10.

*See also:* [outbound dispatch](#outbound-dispatch), [reachability class](#reachability-class)

<a id="multi-binding"></a>
### multi-binding

*(EXTENSION-IDENTITY)* One host machine serving several identities by running one agent per identity: each agent is a distinct local peer with its own keypair, peer id and peer-config. The `bindings` field is not the mechanism. — **Home:** IDENTITY §11.5.
*Not to be confused with:* Not one agent key bound into several identities: overview text says 'an agent participates in multiple distinct identities', but the rule is one agent per identity.

*See also:* [peer-config](#peer-config), [agent](#agent), [identity-binding](#identity-binding)

<a id="multi-entity-result"></a>
### multi-entity result

*Also:* result carrier

*(core)* A handler result that bundles domain entities alongside the primary response; it must be a `system/envelope` carrying them in its own `included` map. — **Home:** core §3.3.

*See also:* [envelope](#envelope), [included](#included), [listing](#listing)

<a id="multi-granter"></a>
### multi-granter

*Also:* system/capability/multi-granter, multi-sig, multi-signature root, K-of-N root, signers, threshold

*(core)* A capability `granter` that is a group of `signers` with a `threshold` K: the capability is valid with K signatures from the set. Such capabilities are root-only, and a K-of-N root is the group's authority, never any one signer's. — **Home:** core §3.6.
*Not to be confused with:* Not a threshold-signature aggregation scheme: K ordinary signatures from the listed signers are verified.

*See also:* [capability](#capability), [granter](#granter), [root](#root), [revocation](#revocation)

<a id="multi-party-deployment"></a>
### multi-party (deployment)

*Also:* trust level

*(EXTENSION-CONTENT)* Said of a system content handler instance that serves callers at non-equivalent trust levels; such an instance must use the namespace-scoped topology. It is decided per handler instance, not by how many peers the deployment has. — **Home:** CONTENT §6.4.1.
*Not to be confused with:* Not 'more than one peer': a multi-peer deployment whose callers are all equally trusted is not multi-party.

*See also:* [namespace-scoped topology](#namespace-scoped-topology), [single-trust-domain topology](#single-trust-domain-topology)

<a id="multiplexed-connection"></a>
### multiplexed connection

*Also:* multiplexed arm

*(core)* A connection with more than one admitted request in flight. A pre-admission refusal on it must not cost an in-flight request its response, which is why closing is not a free choice there. — **Home:** core §4.11. ***Definition owed.***

*See also:* [admission](#admission), [outstanding](#outstanding), [pre-admission refusal](#pre-admission-refusal)

<a id="must-given-compute"></a>
### MUST-given-COMPUTE

*(EXTENSION-COMPUTE)* Required of every peer that implements this extension, though the extension itself is optional. The text applies it to every feature whose result must be deterministic; only resource bounds stay configurable. — **Home:** COMPUTE §10.3. ***Definition owed.***

*See also:* [conformance](#conformance)

<a id="must-ignore"></a>
### MUST-ignore

*Also:* MUST-ignore rule, MUST-ignore-unknowns

*(core)* The handling of a field a reader does not understand: it is preserved on storage and forwarding but does not cause rejection and nothing reads it. A field inside a restriction-bearing container instead fails closed. — **Home:** core §2.10. ***Definition owed.***
*Not to be confused with:* Not 'drop': an ignored field is kept, and it is covered by the content hash.

*See also:* [open type](#open-type), [entity fidelity](#entity-fidelity)

<a id="mutual-verifiability"></a>
### mutual verifiability

*(core)* The negotiation rule for `key_types`: each peer's own identity `key_type` must appear in the other peer's advertised set, so each can verify the other; each still signs with its own. — **Home:** core §4.5.
*Not to be confused with:* Not an intersection: there is no single common key type to pick.

*See also:* [negotiation](#negotiation), [key_type](#keytype)

<a id="n-section"></a>
## N

<a id="name"></a>
### name

*Also:* user-facing name, domain-shaped name

*(EXTENSION-REGISTRY)* The user-facing string a registry resolves to a peer, compared and matched as a flat string with no segment structure. It may be scoped (an `@authority`, a `scheme:` prefix or a known suffix) or bare; dotted, domain-shaped names are allowed. — **Home:** REGISTRY §3; REGISTRY §4. ***Definition owed.***
*Not to be confused with:* Not a tree path or a DNS name, though it may look like one.

*See also:* [bare](#bare), [authority](#authority), [name matcher](#name-matcher), [binding](#binding), [eligibility](#eligibility)

<a id="name-binding"></a>
### name binding

*(EXTENSION-REGISTRY)* A `system/registry/binding` entity stating that a user-facing name refers to a target peer-id, with hashes of transport profiles for reaching it, an issue time, a lifetime and, for issued kinds, a signature by its issuer. Its immutable body lives under its own hash; a separate pointer names the current one. — **Home:** REGISTRY §3; REGISTRY §3b.
*Not to be confused with:* Not the core's path-to-hash binding in the location index, and not a channel binding.

*See also:* [binding](#binding)

<a id="name-matcher"></a>
### name matcher

*Also:* dispatch pattern grammar, dispatch_match, pattern grammar, name pattern

*(EXTENSION-REGISTRY)* The registry's one grammar for matching user-facing names, used by both name dispatch and issuer-policy name constraints. `*` matches any run of characters, including `/`; every other character matches only itself; the match covers the whole name, and no pattern is invalid. — **Home:** REGISTRY §4.
*Not to be confused with:* Not a path glob or shell glob: `?` and `[` are literals, `*` crosses `/`; and not the core's path matcher (§5.4).

*See also:* [eligibility](#eligibility), [broad pattern](#broad-pattern), [issuer policy](#issuer-policy), [name](#name)

<a id="name-path-safety"></a>
### name-path safety

*Also:* name-path-safe, path safety

*(EXTENSION-REGISTRY)* The rules a registry name must meet because it is used as a segment of a storage path: no `/`, no control characters U+0000 through U+0020 or U+007F, and NFC normalization at bind or issue time. A name that fails is refused with `bind_invalid_name` and nothing is stored. — **Home:** REGISTRY §6.3.

*See also:* [two-layer storage](#two-layer-storage), [normalization](#normalization), [register-request](#register-request)

<a id="name-transmitting-backend"></a>
### name-transmitting backend

*Also:* name transmission

*(EXTENSION-REGISTRY)* A backend kind whose consultation sends the queried name to a third party, as a query, a path segment or a document name: `dns-txt`, `well-known-url`, `did-web` and `consensus-anchored`. A distribution's shipped resolver configuration must not make one eligible for an unscoped name; a scoped name such as `alice@example.org` may still reach one. — **Home:** REGISTRY §4.1.
*Not to be confused with:* Not the same as a remote backend: `peer-issued` reads a remote registry but, resolved through the signed root, never puts the queried name in a request.

*See also:* [scoped name](#scoped-name), [resolver-config](#resolver-config), [peer-issued](#peer-issued)

<a id="named-for-forward-compatibility"></a>
### named for forward-compatibility

*Also:* deferred, deferral

*(EXTENSION-RELAY)* Of an entity type or operation: its name is reserved but its behaviour is not specified. An installer must not infer semantics from the name. — **Home:** RELAY header.
*Not to be confused with:* Not a draft or experimental feature: nothing about it may be implemented from the name.

*See also:* [relay mode](#relay-mode)

<a id="named-handle"></a>
### named handle

*Also:* identity_named_handle

*(EXTENSION-IDENTITY)* The handle whose anchor judges a recovery, retirement or revocation of a cert. It is read from the target: for a recovery its `old_handle`; otherwise the target's `attested` key if the target is handle-bearing, else the target's `attesting`. It is never found by walking a chain. — **Home:** IDENTITY §3.6.

*See also:* [anchor](#anchor), [handle](#handle), [handle-bearing](#handle-bearing)

<a id="namespace"></a>
### namespace

*Also:* peer's namespace, own namespace, foreign namespace, non-local namespace, top-level namespace, default namespace, namespace scoping, provisioned namespace

1. *(core)* A peer's namespace: the part of the universal tree under `/{peer_id}/`. The holder of that peer's key is its authority; a peer may hold copies under another peer's namespace without them being authoritative. — **Home:** core §1.4.
   *Not to be confused with:* Not a Linux, XML or Kubernetes namespace: it is a path subtree keyed by peer identity.

2. *(EXTENSION-RELAY)* In a Mode S relay: the path naming one mailbox, under which the relay binds store entries at `system/relay/store/{namespace}/`, and which a receiver polls. By convention a peer's fallback mailbox is the namespace equal to its own peer id. — **Home:** RELAY §3.2. ***Definition owed.***
   *Not to be confused with:* Not a peer's namespace (`/{peer_id}/`): it is a path inside the relay's own tree.

*See also:* [local peer](#local-peer), [path](#path), [peer id](#peer-id), [type](#type), [Hash Tree Presence](#hash-tree-presence), [namespace-scoped topology](#namespace-scoped-topology), [access shape](#access-shape), [system content handler](#system-content-handler), [content namespace](#content-namespace), [store-entry](#store-entry)

<a id="namespace-authority"></a>
### namespace authority

*(core)* The holder of a peer-id's key is the authority for that namespace; only it can produce entities signed with that key. — **Home:** core §1.4.
*Not to be confused with:* Not a certificate authority.

*See also:* [authority](#authority)

<a id="namespace-scoped-topology"></a>
### namespace-scoped topology

*(EXTENSION-CONTENT)* The default, required deployment for any system content handler serving callers at different trust levels: each namespace is scoped by its own grants, ingest also binds each hash under its namespace in the tree, and get serves a hash only if it is bound under the requested namespace. — **Home:** CONTENT §6.4.1.

*See also:* [single-trust-domain topology](#single-trust-domain-topology), [Hash Tree Presence](#hash-tree-presence), [multi-party (deployment)](#multi-party-deployment)

<a id="naming-layer"></a>
### naming layer

*Also:* content layer

*(EXTENSION-TREE)* The tree's paths, as distinct from the content layer, the hashes in the content store. View trees scope the naming layer; scoping which hashes a handler may resolve belongs to the content extension. — **Home:** TREE §8.6.
*Not to be confused with:* Not DNS or a naming service.

*See also:* [view tree](#view-tree), [tree](#tree), [content store](#content-store)

<a id="narrowing"></a>
### narrowing

*Also:* narrow, narrowed to empty, narrowing principle

1. *(core)* Of authority: each step (operator, peer root, handler grant, sub-request) can only reduce what is authorized, never widen it. — **Home:** core §6.8.

2. *(core)* Of a resource: `exclude` removes targets to give the effective set; a resource present but narrowed to empty is admitted and answered `400 path_required`, and must stay distinguishable from an absent one. — **Home:** core §3.3.

3. *(NTS)* Of types: a child type's constraints are equal to or more restrictive than its parent's, so anything valid for the child is valid for the parent. — **Home:** NTS §2.3.

*See also:* [attenuation](#attenuation), [parent](#parent)

<a id="nat-mapping"></a>
### NAT mapping

*Also:* mapping, public NAT mapping, per-socket mapping

*(EXTENSION-NETWORK)* The public address and port a NAT allocates for one local socket; another peer sees it as the source address of a connection from that socket. Because it belongs to one socket, an observed address is meaningful only for the socket that produced it. — **Home:** NETWORK §6.7.3.
*Not to be confused with:* Not a per-host or per-peer address: a different local socket gets a different mapping.

*See also:* [observed address](#observed-address), [symmetric NAT](#symmetric-nat), [punched connection](#punched-connection)

<a id="nat-type"></a>
### NAT type

*Also:* NAT-type detection

*(EXTENSION-NETWORK)* Whether a peer's NAT gives one stable mapping for all destinations (punchable) or a different mapping per destination (symmetric NAT, prefer relay). A peer concludes it from the observed addresses of several reflectors agreeing or disagreeing, never from one. — **Home:** NETWORK §6.7.1. ***Definition owed.***
*Not to be confused with:* Not the full RFC 3489 NAT classification: the text distinguishes only these two outcomes.

*See also:* [NAT mapping](#nat-mapping), [symmetric NAT](#symmetric-nat), [observe-address](#observe-address)

<a id="native-peer"></a>
### native peer

*Also:* browser leg

*(EXTENSION-SIGNALING)* A peer not running in a web browser. It can use raw sockets and the unwrapped signaling surface, which a browser peer, whose only peer-to-peer transport is a WebRTC data channel, cannot; a native peer may publish a `webrtc` transport profile to become directly punchable by browser peers. — **Home:** SIGNALING §2.2; SIGNALING §7.3.1. ***Definition owed.***

*See also:* [browser peer](#browser-peer), [WebRTC substrate](#webrtc-substrate), [wrapped surface](#wrapped-surface)

<a id="negative-scoping"></a>
### negative scoping

*(EXTENSION-TREE)* The rule that a not_found from a published root means only that this root does not bind the key, never that the publisher does not. A publisher may serve different subsets to different audiences, and nothing in the root says which one a consumer got. — **Home:** TREE §3.3a.

*See also:* [published root](#published-root), [not_found](#notfound), [walk](#walk)

<a id="negotiation"></a>
### negotiation

*Also:* negotiate, negotiated, negotiation versus dial, reachability by negotiation, within a channel binding

1. *(core)* At connection setup: the result computed from the responder's `hello` and the initiator's `authenticate` declarations, each listing what it supports in preference order; the responder refuses a declaration it cannot satisfy. — **Home:** core §4.5.

2. *(EXTENSION-NETWORK)* In the network extension: reaching a peer by negotiating a channel with it through signaling, instead of dialing an address. A WebRTC profile is negotiated, so it advertises negotiation parameters and no endpoint. — **Home:** NETWORK §6.5.2d.
   *Not to be confused with:* Not the core's connection-setup negotiation of suite and format.

3. *(core)* What the binding itself settles (its suite, group or version), protected against alteration. Which binding is used is never negotiated; the address names it. — **Home:** core §4.0.
   *Not to be confused with:* Not TLS-style downgrade negotiation between bindings: no bytes are exchanged to choose one.

*See also:* [mutual verifiability](#mutual-verifiability), [channel binding](#channel-binding), [hello](#hello), [transport profile](#transport-profile), [dialer](#dialer), [signaling](#signaling)

<a id="negttl"></a>
### `neg_ttl`

*(EXTENSION-REGISTRY)* An optional duration in milliseconds carried on a negative resolution result (`not_found` from one backend, or `chain_exhausted` from the whole chain) as a hint for how long the miss may be cached. It is a defined top-level field of the result, not an entry in the opaque hints. — **Home:** REGISTRY §2.1, §6a.4. ***Definition owed.***

*See also:* [ttl](#ttl), [resolve / resolution](#resolve-resolution), [resolver-config](#resolver-config)

<a id="nested-prefix"></a>
### nested prefix

*Also:* overlapping prefixes, parent prefix, child prefix, nested config, covering parent config

*(EXTENSION-REVISION)* A versioned prefix lying inside another versioned prefix. Each has its own independent version DAG: a commit at the inner prefix does not version the outer one, and under auto-versioning a write covered by both produces one version in each. — **Home:** REVISION §8.2.
*Not to be confused with:* Not inheritance: each configuration's exclude and merge settings apply only to its own DAG.

*See also:* [prefix](#prefix), [auto-version](#auto-version)

<a id="nesting-depth"></a>
### nesting depth

*(core)* How deep a frame's items go: each array, map and tag head counts one level, the outermost item being depth 1; a frame over the peer's bound is refused. — **Home:** core §4.10.

*See also:* [frame](#frame), [pre-admission refusal](#pre-admission-refusal)

<a id="network-handler"></a>
### network handler

*Also:* system/network, system/network:status, system/network/

*(EXTENSION-NETWORK)* The network extension's handler, at pattern system/network, with the operations maintain-peer, release-peer, status and close, plus observe-address and check-reachability. It is a system handler: normally only the local peer's admin holds grants for it, and its tree writes go to its own managed namespace. — **Home:** NETWORK §3.2.

*See also:* [system handler](#system-handler), [release-peer](#release-peer), [maintain-peer](#maintain-peer), [managed namespace](#managed-namespace), [system/capability/network-reflect](#system-capability-network-reflect)

<a id="never-allocated"></a>
### never allocated

*(core)* A status in the format-code registry for codes permanently excluded from assignment and refused like reserved codes. — **Home:** core §1.2.

*See also:* [NEVER_MATCH](#nevermatch)

<a id="nevermatch"></a>
### NEVER_MATCH

*Also:* sentinel, unmatchable value

*(core)* The value path canonicalization returns for input it cannot make into a valid absolute path; it matches nothing in either operand, is never stored or resolved, and only applies to path scopes. — **Home:** core §5.4.

*See also:* [path-scope](#path-scope), [content hash](#content-hash), [never allocated](#never-allocated)

<a id="next-hop"></a>
### next hop

*Also:* next_hop, next-hop precedence, direct-or-no_route default

*(EXTENSION-RELAY)* The peer a relay forwards to next, chosen from exactly three sources in order: the source route, else the `next_hop` field, else the local route table; a peer with no route table delivers only if the destination is directly reachable, else answers `no_route`. — **Home:** RELAY §3.1.1.

*See also:* [source route](#source-route), [route table](#route-table), [terminal hop](#terminal-hop), [hop](#hop)

<a id="no-path-subject"></a>
### no path subject

*(EXTENSION-TREE)* Of a tree operation: it targets no entity binding, so a `resource` has nothing to name and is not read. `diff`, `create` and `destroy` are of this kind; the handler must not refuse them on `resource` grounds. — **Home:** TREE §2.2a.

*See also:* [BROAD-RESULT / OPTIONAL-FILTER](#broad-result-optional-filter), [base permission](#base-permission), [subject](#subject)

<a id="no-silent-escalation"></a>
### no silent escalation

*Also:* escalation

*(core)* A handler given a caller capability that does not cover a write must not substitute its own grant to make the write succeed; it uses its own grant only for its managed namespace. — **Home:** core §6.8.

*See also:* [managed namespace](#managed-namespace), [serve bound](#serve-bound), [live](#live)

<a id="no-metadata-invariant"></a>
### no-metadata invariant

*(EXTENSION-CONTENT)* A blob carries nothing but its structure (size, chunking, chunk list): no media type, name or description, and its chunk payloads are never compressed. Meaning lives on the referencing entity or a descriptor, so the same bytes always give the same blob hash. — **Home:** CONTENT §2.3.

*See also:* [blob](#blob), [content pattern](#content-pattern), [dedup](#dedup)

<a id="non-canonical-ecf"></a>
### non-canonical ECF

*Also:* non_canonical_ecf

*(core)* Bytes that decode as CBOR (well-formed) but are not in canonical form, including any CBOR tag; refused `400 non_canonical_ecf`. — **Home:** core §4.7.

*See also:* [ECF (Entity Canonical Form)](#ecf-entity-canonical-form), [malformed](#malformed), [error code](#error-code)

<a id="non-default-tree"></a>
### non-default tree

*Also:* system/tree/config, staging tree, translation tree, sub-peer, peer-within-a-peer, tree_id

*(EXTENSION-TREE)* A tree other than the default one, made with `create` and named by a `tree_id`. It has its own location index and shares the content store; writes to it reach no extension consumers unless some are registered for it. — **Home:** TREE §7. ***Definition owed.***

*See also:* [default tree](#default-tree), [view tree](#view-tree), [tree](#tree), [context](#context)

<a id="non-interactive-replay-window"></a>
### non-interactive replay window

*Also:* replay window

*(core)* A request that does not arrive on its author's own session over a secure binding is authenticated and authorized by its own bytes but not proven fresh: until its `expires_at` it can be presented again at its audience. — **Home:** core §1.4.

*See also:* [once](#once), [secure binding](#secure-binding), [audience](#audience)

<a id="non-lossy-projection"></a>
### non-lossy projection

*(core)* The rule that when an implementation narrows a request's resource targets to the effective set before the handler runs, it must still let the handler tell a genuinely absent `resource` from one present but narrowed to empty. — **Home:** core §3.3.

*See also:* [absent case](#absent-case), [BROAD-RESULT / OPTIONAL-FILTER](#broad-result-optional-filter), [dispatch](#dispatch)

<a id="nonce"></a>
### nonce

*(EXTENSION-SIGNALING)* A value in the native coordination messages that correlates a response with its request; the response echoes it. It is a correlator, not a secret: anyone who can collect the bucket can read and echo it. — **Home:** SIGNALING §6.4.
*Not to be confused with:* Not a cryptographic secret nonce; authenticity comes from the signature.

*See also:* [connect-request / connect-response](#connect-request-connect-response), [bucket](#bucket), [session_id](#sessionid), [connectivity check](#connectivity-check)

<a id="normalization"></a>
### normalization

*Also:* normalize, normalized, normalization symmetry, case_normalization

1. *(core)* Turning a wire URI into a path: strip the `entity://` scheme and prepend `/`; input not starting with `entity://` is unchanged. Canonicalization then qualifies peer-relative paths with the local peer id. — **Home:** core §1.4.
   *Not to be confused with:* Not Unicode normalization: only the URI form changes.

2. *(EXTENSION-REGISTRY)* Of a registry name: NFC normalization plus, when `local-name-config.case_normalization` is `lower`, lowercasing. `:bind` applies it before storing and `:resolve` applies the same steps before lookup, so the normalized form is the storage key. — **Home:** REGISTRY §6.5.

*See also:* [path](#path), [URI](#uri), [name-path safety](#name-path-safety)

<a id="normative-algorithm-status"></a>
### NORMATIVE (algorithm status)

*Also:* NORMATIVE

*(core)* As an algorithm status: deterministic — every implementation must produce identical output for identical input. — **Home:** core §7.
*Not to be confused with:* Not just 'binding text': it means byte-exact reproducible output.

*See also:* [REFERENCE (algorithm status)](#reference-algorithm-status), [conformance](#conformance), [normative home](#normative-home)

<a id="normative-home"></a>
### normative home

*(core)* The one section that states a rule; a row elsewhere that restates it names that section. — **Home:** core §9.1.

<a id="notfound"></a>
### `not_found`

1. *(EXTENSION-TREE)* Of a trie walk or published root: the answer a node that resolved gives when it does not hold the key. It is scoped to the root asked and is never authoritative non-existence. — **Home:** TREE §3.8.
   *Not to be confused with:* Not 'the key does not exist anywhere', and not incomplete_walk.

2. *(EXTENSION-TREE)* Of a view tree: the answer to a read outside the view's scope, which must be indistinguishable from a path that does not exist. — **Home:** TREE §8.2.
   *Not to be confused with:* Not 403: hiding, not refusing.

*See also:* [incomplete_walk](#incompletewalk), [negative scoping](#negative-scoping), [view tree](#view-tree)

<a id="notification"></a>
### notification

1. *(EXTENSION-SUBSCRIPTION)* The system/subscription/notification entity a subscription sends, as the params of an inbox receive, for each matching change: subscription id, event type, changed path, new and previous hashes. Delivery is best-effort: a notification missed while the subscriber is disconnected is not resent. — **Home:** SUBSCRIPTION §2.2.
   *Not to be confused with:* Not a message to a person and not queued: at most once while disconnected; gaps are found by gap detection.

2. *(EXTENSION-SUBSCRIPTION)* The internal signal a tree change produces inside a peer, which the subscription extension matches against subscription patterns; the core calls it a tree-change event. — **Home:** SUBSCRIPTION §4.1. ***Definition owed.***

*See also:* [subscription](#subscription), [include_payload](#includepayload), [gap detection](#gap-detection), [tree-change event](#tree-change-event), [per-subscription ordering](#per-subscription-ordering)

<a id="null-and-absent"></a>
### null and absent

*Also:* absent, null

*(NTS)* An absent field (key not present) and a field present with null are different bytes and so different content hashes; optional fields should be left absent rather than null. — **Home:** NTS §2.4.
*Not to be confused with:* Not interchangeable as in JSON APIs: the choice changes the entity's identity.

*See also:* [optional](#optional), [content hash](#content-hash), [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="null-node"></a>
### null node

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* A term of the pairwise trie merge, which is gone. — **Home:** REVISION §5.5.
*Not to be confused with:* Not a node holding a null value.

*See also:* [merge](#merge)

<a id="o-section"></a>
## O

<a id="observability-class"></a>
### observability class

*Also:* capability-controlled, public, local-namespace, convergent

*(EXTENSION-SUBSCRIPTION)* The label a specification gives each of its types and states for who can see it: capability-controlled (only with a covering capability), public (meant to be discoverable), local-namespace (held at one peer, not a discovery surface), or convergent (the cross-peer surface is the propagation channel itself). — **Home:** SUBSCRIPTION §7.4. ***Definition owed.***

*See also:* [subscription](#subscription), [notification](#notification)

<a id="observable-operation-budget"></a>
### observable operation budget

*Also:* metering, operation count compute charges, operations ceiling

*(EXTENSION-COMPUTE)* One per evaluate() step and nothing else, with resolving a hash costing nothing: this is how the `operations` ceiling of an evaluation, whose exhaustion is `budget_exhausted`, is charged. Given the same expression, inputs and budget, every conformant implementation runs out at the same step; any extra private guard must fail outside this budget, never as `budget_exhausted`. — **Home:** COMPUTE §4.2.
*Not to be confused with:* Not CPU time or host steps: a compiled engine must charge the steps the reference evaluator would.

*See also:* [budget](#budget), [alternate engine](#alternate-engine)

<a id="observational-discovery"></a>
### observational discovery

*Also:* observational reverse index, recorded discovery

*(core)* A discovery strategy in which the discoverer records location or derived state as it ingests or issues entities (for example a hash→path reverse index), rather than computing a path from a scheme. — **Home:** core §3.5.

*See also:* [revocation](#revocation), [capability](#capability)

<a id="observe-address"></a>
### observe-address

*Also:* observed-address reflection, reflection, system/network/observe-address-result

*(EXTENSION-NETWORK)* A network operation that returns to the caller the source IP:port the responder saw on the connection the request arrived on, so a peer can learn how it looks from outside its NAT. It is gated by system/capability/network-reflect. — **Home:** NETWORK §6.7.1.
*Not to be confused with:* Not a STUN server: a browser's ICE agent cannot use it.

*See also:* [observed address](#observed-address), [reflector](#reflector), [reachability facts](#reachability-facts), [system/capability/network-reflect](#system-capability-network-reflect)

<a id="observed-address"></a>
### observed address

*Also:* observed_address, observed source, observed source address, responder-side fact

*(EXTENSION-NETWORK)* The transport-layer source address of the connection a request arrived on, as the responder saw it; for a peer behind NAT it is that peer's public mapping. It is a fact seen from the responder's side, is never taken from the request body, and is never stored in a durable address field. — **Home:** NETWORK §6.7.1.
*Not to be confused with:* Not a dialable endpoint: the address fields the extension stores elsewhere mean 'where I dial this peer'.

*See also:* [observe-address](#observe-address), [NAT mapping](#nat-mapping), [reflector](#reflector)

<a id="offer"></a>
### offer

*Also:* offer[k], system/signaling:offer, webrtc/offer

1. *(channel)* In the ecs binding, the initiator's opening: the prefix "ECS" 0x01 and 1–16 suite names in preference order. The responder continues under the first, asks for a retry under another, or refuses. — **Home:** CHANNEL-ECS §2. ***Definition owed.***

2. *(EXTENSION-SIGNALING)* The signaling operation that deposits an opaque blob at a rendezvous key. — **Home:** SIGNALING §4.3.
   *Not to be confused with:* Not an SDP offer.

3. *(EXTENSION-SIGNALING)* In the WebRTC substrate: the `webrtc/offer` coordination entity carrying a peer's SDP offer, answered by `webrtc/answer`. — **Home:** SIGNALING §6.5.

*See also:* [opening](#opening), [channel binding](#channel-binding), [negotiation](#negotiation), [collect](#collect), [bucket](#bucket), [deposit](#deposit), [glare](#glare), [offerer determination](#offerer-determination)

<a id="offerer-determination"></a>
### offerer determination

*Also:* perfect negotiation, polite / impolite, rollback

*(EXTENSION-SIGNALING)* The WebRTC rule for which peer's offer wins a glare: the peer whose peer-id sorts lower is impolite and keeps its offer; the higher is polite, rolls back its own offer and answers. In pair mode the higher peer should not offer at all. — **Home:** SIGNALING §6.5.
*Not to be confused with:* Not who dials: both peers' ICE agents still send outbound.

*See also:* [glare](#glare), [session_id](#sessionid), [initiator / responder](#initiator-responder)

<a id="on-its-own-behalf"></a>
### on its own behalf

*Also:* handler's own behalf

*(core)* An access a handler makes exercising no principal's authority (an autonomous bookkeeping write, its managed namespace, a continuation's own dispatch); its own grant, and only that, authorizes it. — **Home:** core §6.8.

*See also:* [live](#live), [managed namespace](#managed-namespace)

<a id="on-chain-governance"></a>
### on-chain governance

*Also:* on_chain, governance-on-chain, DAO

*(EXTENSION-GROUP)* The governance pattern in which the group's authority comes from an oracle, or a quorum of oracles, that attests the outcomes of proposals decided by an outside mechanism such as a smart contract. The outside mechanism is opaque to the protocol; the pattern is documented but not validated. — **Home:** GROUP §5.4.

*See also:* [oracle](#oracle), [governance](#governance)

<a id="once"></a>
### `once`

*Also:* system/once, at-most-once, once record, once offer

*(EXTENSION-ONCE)* At-most-once execution as an extension: a request handed to `system/once:execute` runs at most once at this peer before its `expires_at` plus the extension's margin, or is refused. A peer offering it binds `system/once/offer`, declaring the longest lifetime it accepts (`max_ms`). It is not a flag on the request: a peer without the extension refuses `404 handler_not_found` before the request runs. — **Home:** ONCE §1.1.
*Not to be confused with:* Not exactly-once delivery: a request may be refused, and a lost answer is learned by resending. Not a core feature: the core keeps no record of requests (core §4.2a).

*See also:* [expires_at](#expiresat), [non-interactive replay window](#non-interactive-replay-window), [outcome](#outcome)

<a id="onerror"></a>
### `on_error`

*Also:* error delivery, compensation path

*(EXTENSION-CONTINUATION)* The delivery spec of a continuation that receives error results instead of `deliver_to`. Delivery to it is best effort: if it fails nothing is retried or suspended, and a lost marker is bound. — **Home:** CONTINUATION §2.1.
*Not to be confused with:* Not a compensating transaction: it delivers the error result onward and undoes nothing.

*See also:* [deliver_to](#deliverto), [chain-error marker](#chain-error-marker), [forward continuation](#forward-continuation)

<a id="op-type-name"></a>
### op-type name

*Also:* canonical op-type name, -request / -result

*(core)* The canonical type name for a handler operation's input and output, {handler-path}/{op-name}-request and {handler-path}/{op-name}-result, required when the type is extension-defined and new. Some network extension types predate it and keep their old names. — **Home:** core §3.7.

*See also:* [handler](#handler), [type](#type)

<a id="open-type"></a>
### open type

*Also:* open types, additional properties

*(core)* Entities may carry fields in `data` that their type does not define; such fields must be preserved on storage and forwarding, are covered by the content hash, and are not a reason to reject. — **Home:** core §2.10.
*Not to be confused with:* The frame's envelope map is closed; the rule governs `data` only.

*See also:* [MUST-ignore](#must-ignore), [entity fidelity](#entity-fidelity), [lossless parse](#lossless-parse)

<a id="opening"></a>
### opening

*Also:* openings

*(core)* The first bytes a channel binding sends on a stream; a listener serving several bindings tells them apart by these and closes with no byte at the first byte that fits none. — **Home:** core §4.0a. ***Definition owed.***

*See also:* [channel binding](#channel-binding), [offer](#offer)

<a id="operation"></a>
### operation

*Also:* operations, operation name, operation-spec

*(NTS)* A named action a handler performs; an EXECUTE names one, the handler's manifest lists its operations with input and output types, and a grant's `operations` dimension says which may be called. — **Home:** NTS §10.4. ***Definition owed.***

*See also:* [handler](#handler), [params](#params), [operation-existence](#operation-existence), [EXECUTE](#execute)

<a id="operation-existence"></a>
### operation-existence

*(core)* The dispatch test of whether the handler implements the named operation and has a runnable body; failure is `501 unsupported_operation`, and it runs only after the permission check passes. — **Home:** core §6.5.

*See also:* [operation](#operation), [oracle](#oracle)

<a id="operational-key"></a>
### operational key

*(EXTENSION-ROLE)* In identity deployments, a key with a live certification attestation under the identity's trusted quorum; it is the usual caller of `system/role:assign`, acting through the local peer→operational-key capability. — **Home:** ROLE §1.5.

*See also:* [controller](#controller), [assigner / assignee](#assigner-assignee)

<a id="operational-state"></a>
### operational state

*Also:* operational state types

1. *(core)* Entities describing a peer's runtime configuration, transport bindings and peer relationships, stored under reserved paths (`system/transport/`, `system/config/`, `system/peer/`, `system/connection/`) and handled as ordinary tree entities. — **Home:** core §3.13.

2. *(EXTENSION-TREE)* Peer-local runtime memory outside the entity tree, one place a tracked trie root may be kept; it is not discoverable or synced and is lost on restart. — **Home:** TREE §3.4.1.

*See also:* [tree](#tree), [operational unbind](#operational-unbind), [tracked root](#tracked-root)

<a id="operational-unbind"></a>
### operational unbind

*(core)* Removing a path's binding (no new hash), which emits `deleted`. — **Home:** core §6.10. ***Definition owed.***

*See also:* [operational state](#operational-state)

<a id="operator"></a>
### operator

*Also:* operator-facing, party that configures a peer

1. *(core)* The party that configures a peer: its policy, grants and security configuration. The core uses the word without defining it and does not distinguish it from a user or caller. — **Home:** core §6.8. ***Definition owed.***
   *Not to be confused with:* Not a Kubernetes operator, and not the caller of a request.

2. *(EXTENSION-REGISTRY)* Of a registry or resolving peer: the party running it, who decides what a curated registry signs, approves or denies queued requests, and may override the shipped name-disclosure default on its own peer. It acts through its own capabilities; the wire carries no operator identity, key or request field. — **Home:** REGISTRY §6a.8, §6a.9, §4.1. ***Definition owed.***
   *Not to be confused with:* Not a separate wire principal: an operator acts as its own peer, under its own grants.

*See also:* [policy entry](#policy-entry), [max_scope](#maxscope), [issuer policy](#issuer-policy)

<a id="operator-trust-override"></a>
### operator-trust override

*(EXTENSION-SUBSTITUTE)* Explicit local configuration by which an operator lets specific sources it authored be consulted without signature verification. It is never inferred, the consultation must report that it skipped the check, and the default is to verify. — **Home:** SUBSTITUTE §4.
*Not to be confused with:* Not a relaxation of what is on the wire: entries are still signed by default.

*See also:* [trust contract](#trust-contract), [substitute source](#substitute-source)

<a id="optional"></a>
### `optional`

*Also:* optional field, field-spec flag

*(NTS)* The field-spec flag that, when true, lets the field be absent; the default is false. A new entity should leave an unused optional field absent, not null. — **Home:** NTS §4.2. ***Definition owed.***

*See also:* [field-spec](#field-spec)

<a id="oracle"></a>
### oracle

*Also:* two-valued oracle

1. *(core)* A response pattern that lets a caller learn hidden state by probing (for example `501` against `403` revealing a handler's operations); the dispatch order is fixed to close such oracles. — **Home:** core §6.5. ***Definition owed.***

2. *(EXTENSION-GROUP)* In on-chain governance, a trusted party that signs off on the outcomes of proposals decided outside the protocol; a K-of-N group of oracles is recommended over a single one. — **Home:** GROUP §5.4.
   *Not to be confused with:* Not the core sense (a response pattern that leaks hidden state), and not a conformance oracle.

*See also:* [operation-existence](#operation-existence), [conformance profile](#conformance-profile), [conformance oracle](#conformance-oracle), [on-chain governance](#on-chain-governance)

<a id="origin"></a>
### origin

*Also:* fourth actor, party serving the bytes, byte-server, hostile origin, host, withholding

1. *(EXTENSION-REGISTRY)* The party that serves a registry's bytes, such as a bucket, a CDN or a mirror, which for a static registry is not the registry that signs them. It can choose which signed artifact answers a read and can withhold an artifact indefinitely, but cannot forge a signature, alter a body or move the consumer's clock. — **Home:** REGISTRY §6a.1a.
   *Not to be confused with:* Not a web origin (scheme, host, port) and not the server behind a CDN edge: here it means whoever serves the bytes, a CDN included.

2. *(EXTENSION-TREE)* The party that serves a published root and its trie nodes to a consumer, which need not be the publisher. It may withhold nodes or a newer root; the walk contract makes a withheld node visible, but a withheld newer root cannot be told apart from no republish. — **Home:** TREE §3.3a. ***Definition owed.***

*See also:* [association check](#association-check), [withheld revocation](#withheld-revocation), [transport-trusted](#transport-trusted), [walk](#walk), [publisher](#publisher), [consumer](#consumer), [incomplete_walk](#incompletewalk), [published root](#published-root)

<a id="origination"></a>
### origination

*Also:* locally-originated, autonomous origination, originate

*(core)* A request a peer itself starts rather than forwards — a locally-originated outbound request or sub-dispatch, including one a handler starts with no external caller. — **Home:** core §1.4. ***Definition owed.***

*See also:* [on its own behalf](#on-its-own-behalf)

<a id="originator"></a>
### originator

*(EXTENSION-RELAY)* The peer that authors and signs the inner envelope and sends the first `forward-request`. It may dictate the path as a source route, and its signed deadline is what the outer `expires_at` copies. — **Home:** RELAY §3.1. ***Definition owed.***

*See also:* [inner envelope](#inner-envelope), [origin](#origin)

<a id="orphan"></a>
### orphan

*Also:* orphan version, orphaned writes, no-orphan invariant, stale-head application

1. *(EXTENSION-REVISION)* A version entry in the content store that no head pointer references, as when two concurrent head advances overwrite each other. The no-orphan invariant requires every version entry created to stay reachable through parents from some head pointer; breaking it is non-conformant. — **Home:** REVISION §6.1.
   *Not to be confused with:* Not a version with missing parents: an orphan has its ancestry; what it lacks is a pointer that reaches it.

2. *(EXTENSION-REVISION)* Of writes: bindings that landed in the live tree while an operation held a stale head, so no version descending from the head it meant to advance captures them. — **Home:** REVISION §4.4.4.

*See also:* [head](#head), [version-transcription operation](#version-transcription-operation), [auto-version](#auto-version)

<a id="orphaned-continuation"></a>
### orphaned continuation

*(EXTENSION-CONTINUATION)* A standing continuation at a path to which nothing delivers any more; it will never advance. Harmless but wasted tree space. — **Home:** CONTINUATION §6.3.

*See also:* [orphan](#orphan), [standing continuation](#standing-continuation)

<a id="oscillation"></a>
### oscillation

*Also:* oscillation detection, detect_oscillation, oscillation_detected, oscillation_depth, oscillation recovery, precise cycling conditions, merge cycle

*(EXTENSION-REVISION)* *Retired in REVISION 3.19.* A merge cycle that recreated a recent state. A derived version writes nothing, so going in ends (REVISION §3.6). — **Home:** REVISION §3.6.

*See also:* [merge](#merge), [source-wins / target-wins](#source-wins-target-wins), [conflict entity](#conflict-entity), [resolve / resolution](#resolve-resolution)

<a id="out-of-band"></a>
### out-of-band

*Also:* out_of_band, out-of-band seeding, out-of-band arming

1. *(EXTENSION-REGISTRY)* As a binding kind and trust-anchor variant (`out-of-band` / `out_of_band`): a binding that rests on explicit user input. It is the kind carried by the synthesized result of a pin, and as a chain entry it matches only when configured as one explicitly. — **Home:** REGISTRY §2.4, §4.1.2.

2. *(EXTENSION-REGISTRY)* Of configuration: written by a route other than the defining operation, such as a CLI flag, a distribution package or a direct tree write. Such a write is only a seed for the stored entity and carries no acknowledgement, so a violating seeded configuration is reported at every load. — **Home:** REGISTRY §4.3.1, §6a.9.2.

*See also:* [pin](#pin), [seed](#seed), [store-first rule](#store-first-rule), [trust anchor](#trust-anchor)

<a id="out-of-band-re-establishment"></a>
### out-of-band re-establishment

*(EXTENSION-IDENTITY)* Recovery for an identity whose contacts hold no cached quorum-publish: the user sends contacts a fresh signed introduction and they accept the new identity on first use. The protocol's recovery check cannot help them. — **Home:** IDENTITY §9.4.

*See also:* [quorum-publish](#quorum-publish), [contacts entry](#contacts-entry), [trust](#trust)

<a id="outbound-dispatch"></a>
### outbound dispatch

*Also:* dispatch ladder, dispatch_remote, dispatcher, peer-initiated dispatch

*(EXTENSION-NETWORK)* How the network extension routes an EXECUTE addressed to a remote peer: reuse an active connection, present a held capability, dial the target's transport profiles by reachability class, try the live-establishment seam, then the store-and-forward fallback, then queue or fail. The same path serves every peer-to-peer EXECUTE, whichever peer starts it. — **Home:** NETWORK §10.

*See also:* [most-live wins](#most-live-wins), [reachability class](#reachability-class), [pending delivery](#pending-delivery), [handler-initiated outbound dispatch](#handler-initiated-outbound-dispatch), [seam](#seam)

<a id="outcome"></a>
### outcome

*Also:* not admitted, outcome unknown, outcome contract

*(core)* What a caller can know of a request it sent: one refused `503 session_closing`, or outstanding at the other end's `CLOSE` over a secure binding, was not admitted; after `connection_broken`, or a `CLOSE` over a binding that is not secure, the outcome is unknown. — **Home:** core §4.0.

*See also:* [once](#once), [outstanding](#outstanding), [secure binding](#secure-binding), [outcome contract](#outcome-contract)

<a id="outcome-contract"></a>
### outcome contract

*(core)* A requirement on what happens to each admitted request (answered or explicitly refused), not a throughput or latency bar. — **Home:** core §4.9.

*See also:* [outcome](#outcome)

<a id="outer-tls"></a>
### outer TLS

*Also:* beneath the binding, terminator

*(channel)* A TLS connection carrying the session from outside it (`wss://`, a TLS-terminating proxy). It is transport beneath the binding, not a binding, and nothing in the session reads it. — **Home:** CHANNEL-PLAIN §6.
*Not to be confused with:* Not the session's security: only a secure channel binding counts.

*See also:* [channel binding](#channel-binding), [secure binding](#secure-binding)

<a id="outstanding"></a>
### outstanding

*Also:* in flight, outstanding request

*(core)* Of a request: sent and not yet answered by a response that passes the response tests; a forged or failing response leaves it outstanding until its deadline. — **Home:** core §3.3. ***Definition owed.***

*See also:* [outcome](#outcome), [multiplexed connection](#multiplexed-connection)

<a id="override-prohibition"></a>
### override prohibition

*Also:* override-prohibited

*(EXTENSION-COMPUTE)* The rule that the builtin handlers at system/compute/builtins/* are fixed: a registration targeting one of those paths must be rejected, however it arrives, so that two peers cannot disagree about what a builtin does. — **Home:** COMPUTE §3.5.

*See also:* [builtin](#builtin), [inline expression type](#inline-expression-type)

<a id="own-resolution"></a>
### own resolution

*(EXTENSION-REVISION)* A peer's own configuration resolving a conflict a sync merge left open, bound as a version on top of the derived one: a write. It never answers a [resolution](#resolution), and a handler in it is handed exactly two entities in content order. — **Home:** REVISION §5.1.

<a id="ownership-proof"></a>
### ownership proof

*Also:* layer 1, layer-1 proof, peer-id control, ownership-proof layer 1

*(EXTENSION-REGISTRY)* Layer 1 of live registration: a signature by `target_peer_id` over the `register-request` (and over each `renew-request` and `revoke-request`), carried in the request's `included` map. It proves the requester holds the key of the peer id the name will point at, so nobody can register someone else's peer id; a missing or wrong proof is `401 signature_invalid` and publishes nothing. — **Home:** REGISTRY §6a.9.

*See also:* [register-request](#register-request), [issuer policy](#issuer-policy), [layer](#layer)

<a id="p-section"></a>
## P

<a id="pair"></a>
### pair

*Also:* pair_key

*(EXTENSION-SIGNALING)* The rendezvous key mode whose input is the two peers' canonical peer-ids sorted byte-wise and joined by the separator, so exactly those two peers meet. Its key is derivable from the identities. — **Home:** SIGNALING §3.2.

*See also:* [mode](#mode), [linkability leak](#linkability-leak), [offerer determination](#offerer-determination), [peer id](#peer-id)

<a id="params"></a>
### `params`

*Also:* params.data, captured environment

1. *(core)* An EXECUTE's operation-specific input: an entity whose type is the operation's `input_type`; `params` and `result` carry materialized entities, not raw values. — **Home:** core §3.4.

2. *(EXTENSION-CONTINUATION)* In a continuation entity: the pre-built params of its future dispatch, stored at install. The dispatch mode decides how the arriving result is combined with them. — **Home:** CONTINUATION §2.1.

*See also:* [materialized](#materialized), [operation](#operation), [path-as-resource convention](#path-as-resource-convention), [dispatch mode](#dispatch-mode), [forward continuation](#forward-continuation)

<a id="parent"></a>
### parent

*Also:* child, parent type, parent capability, parent_chain_id, parent group, child group, children

1. *(core)* Of a type: the type named by `extends`; the child inherits all its fields. — **Home:** core §2.9.

2. *(core)* Of a path: a prefix under which child paths exist (`has_children`). — **Home:** core §3.9. ***Definition owed.***

3. *(core)* Of a dispatch: the handler that made an internal sub-request; the child handler context inherits author and caller capability. — **Home:** core §6.8. ***Definition owed.***

4. *(NTS)* Of a capability: the capability it was delegated from, referenced by hash; a root capability has none. — **Home:** NTS §9.11.
   *Not to be confused with:* Not a filesystem parent or a parent commit.

5. *(NTS)* Of a chain: the chain whose continuation dispatched a sub-chain. — **Home:** NTS §10.6.

6. *(EXTENSION-GROUP)* Of a subgroup: the group that records, with its quorum's signature, that the subgroup belongs under it; the subgroup is the child group. — **Home:** GROUP §3.4.

7. *(EXTENSION-GROUP)* Of a membership in a federation: the group named by `derived_from_parent`, whose membership gates the member's membership in a partnership group. — **Home:** GROUP §7.4. ***Definition owed.***

8. *(EXTENSION-GROUP)* Of a split: the source group, dissolved after its members are distributed among the new (child) groups. — **Home:** GROUP §6.5. ***Definition owed.***

*See also:* [capability](#capability), [minted_under](#mintedunder), [delegation](#delegation), [subgroup](#subgroup), [cascading membership](#cascading-membership), [split](#split)

<a id="parent-managed"></a>
### parent-managed

*(EXTENSION-IDENTITY)* A configuration in which parents hold the controller keys of a subject's identity: the subject uses agents, controller signatures come from parental hardware, and the subject acquires their own keys over time through quorum updates. — **Home:** IDENTITY §11.9.
*Not to be confused with:* 'Parent' is a human guardian, not a capability's `parent` field.

*See also:* [subject](#subject), [quorum-update](#quorum-update)

<a id="partial-application"></a>
### partial application

*Also:* partial_applied, pre-write rejection

*(EXTENSION-REVISION)* The outcome when a binding write inside a multi-path revision operation (merge, checkout, cherry-pick, revert) is rejected: that path and all later ones are not applied, the operation returns `partial_applied` with the unapplied paths, and the head is not rolled back. — **Home:** REVISION §4.4.4.
*Not to be confused with:* Not a cascade halt: a 207 means the binding did land; it is reported in `cascade_warnings` and the operation continues.

*See also:* [merge](#merge), [intermediate version](#intermediate-version), [cascade halt](#cascade-halt)

<a id="partial-prefix"></a>
### partial prefix

*Also:* partial-prefix matcher

*(core)* A policy `peer_pattern` value ending in `*` (like `00abc*`), in either encoding; it is not a valid form and `configure` refuses it. — **Home:** core §6.2.

*See also:* [pattern](#pattern), [peer id](#peer-id)

<a id="partial-sync-condition"></a>
### partial-sync condition

*Also:* blob_pending_sync, sync event

*(EXTENSION-CONTENT)* A blob or one of its chunks has not yet arrived in the local content store during sync. Where the peer has sync-state visibility, reassembly and get answer 503 `blob_pending_sync`, which the caller must treat as retryable; otherwise the answer is 404 `blob_not_found`. — **Home:** CONTENT §3.4.

*See also:* [sync-state visibility](#sync-state-visibility), [`missing` (content response)](#missing-content-response)

<a id="path"></a>
### path

*Also:* segment, system/tree/path, path rules

*(core)* A UTF-8 string naming a location in the universal tree; at rest every path is absolute, `/{peer_id}/…`, and a path with no leading `/` is peer-relative notation for the local peer's namespace. Paths contain no control characters and no empty segments. — **Home:** core §1.4.
*Not to be confused with:* Not a filesystem path: a path may be bound to an entity and be a prefix of other paths at once.

*See also:* [normalization](#normalization), [namespace](#namespace), [pattern](#pattern), [absolute path](#absolute-path), [peer-relative](#peer-relative), [`system/tree/path`](#system-tree-path)

<a id="path-hint"></a>
### path hint

*Also:* authorization hint, hint path

*(EXTENSION-COMPUTE)* The optional path on a compute/lookup/hash: at install, the entity there must have the referenced hash and be readable by the caller, and the hash is then sealed into the subgraph's authorized set. It has no role at evaluation time. — **Home:** COMPUTE §2.1.
*Not to be confused with:* Not where the value is read from: evaluation reads by hash only.

*See also:* [install](#install), [tier](#tier), [subgraph](#subgraph)

<a id="path-link-index"></a>
### path link index

*Also:* path_filter, backlink, path annotation

*(EXTENSION-QUERY)* An index from a tree path to the entities whose `system/tree/path` fields reference it; `path_filter` queries it. Only fields typed as paths count, not strings that happen to look like paths. — **Home:** QUERY §2.3.

*See also:* [path reference](#path-reference), [hash reference](#hash-reference), [dual reference](#dual-reference)

<a id="path-reference"></a>
### path reference

*Also:* system/tree/path reference

*(EXTENSION-QUERY)* A field of type `system/tree/path`, whose referent is whatever is bound at that path now, so it follows changes without any cascade. — **Home:** QUERY §11.2.

*See also:* [path link index](#path-link-index), [hash reference](#hash-reference), [dual reference](#dual-reference), [`system/tree/path`](#system-tree-path)

<a id="path-as-resource-convention"></a>
### path-as-resource convention

*(core)* When an operation acts on a tree path the caller needs authorization for, that path should travel in the EXECUTE's `resource` field rather than inside `params`, so the dispatch-level check sees it. — **Home:** core §3.2.

*See also:* [params](#params), [resource](#resource), [pattern](#pattern)

<a id="path-prefix-zone-summary"></a>
### path-prefix zone summary

*Also:* zone summary, ancestor prefix, primitive-ordered field, data-skipping

*(EXTENSION-QUERY)* Per-prefix statistics (min, max, count, null count) kept for each primitive-ordered field of each type under every ancestor prefix of a bound entity's path, so a range query can skip a whole subtree whose range cannot match. — **Home:** QUERY §2.5.

*See also:* [secondary index](#secondary-index), [field index](#field-index)

<a id="path-scope"></a>
### path-scope

*Also:* system/capability/path-scope, id-scope, system/capability/id-scope

*(core)* The scope type for grant dimensions whose values are tree paths (`handlers`, `resources`): `include`/`exclude` hold paths, canonicalized and path-matched. Identifier dimensions (`operations`, `peers`) use id-scope, matched literally. — **Home:** core §3.6.

*See also:* [id-scope](#id-scope), [pattern](#pattern), [capability](#capability), [NEVER_MATCH](#nevermatch)

<a id="pathprefix"></a>
### `path_prefix`

*Also:* cross-peer wildcard scope

*(EXTENSION-QUERY)* In a query expression: limits results to entities under a tree prefix, canonicalized like a path. `""` is the local peer's whole tree, a peer-relative prefix is under the local peer, and `"/"` is every peer. — **Home:** QUERY §4.1.
*Not to be confused with:* A broad prefix does not widen what is returned: per-result capability filtering still applies.

*See also:* [query expression](#query-expression)

<a id="paths-filter"></a>
### paths filter

*Also:* paths[]

*(EXTENSION-TREE)* The optional `paths` list of `extract`: relative paths under the prefix to include. A well-formed path that binds nothing is silently left out; a malformed one fails the whole request with 400 `invalid_path`. — **Home:** TREE §6.1.

*See also:* [extract](#extract), [prefix-relative key](#prefix-relative-key)

<a id="pattern"></a>
### pattern

*Also:* handler pattern, pattern path, pattern target, pattern subject, pattern_frame, peer wildcard, subtree pattern, pattern constraint

1. *(core)* Of a scope or resource target: a path ending in `*` that stands for a subtree (and `/*/…` for any peer), canonicalized to absolute before matching; a target that is one ranges over many paths. — **Home:** core §5.4.
   *Not to be confused with:* Not a glob or regex: only exact, trailing-`*` and peer-wildcard forms exist.

2. *(core)* Of id-scope (`operations`, `peers`): a literal string, with bare `*` matching anything and trailing `/*` matching a literal segment-prefix. — **Home:** core §3.6.

3. *(core)* Of a handler: its pattern path, the tree location where the handler entity is bound; dispatch returns it with the remaining suffix. — **Home:** core §6.1.

4. *(core)* Of a manifest or HandlerInfo: the `pattern` field may carry glob notation as advertisement only; the dispatcher does not interpret it. — **Home:** core §3.7.

5. *(EXTENSION-REVISION)* Of a revision `exclude`, `exclude_types` or merge-configuration `pattern`: one of exactly four forms matched by `glob_match` — `*` (everything), `<literal>/*` (subtree at any depth), `*<literal>` (byte suffix of the whole string), or `<literal>` (exact). Any other pattern, including `**`, is rejected when the configuration is written. — **Home:** REVISION §2.4.
   *Not to be confused with:* Not a shell or gitignore glob: there is no `**`, no single-segment `*` and no infix wildcard; only the suffix form goes beyond the core pattern rule.

*See also:* [path-scope](#path-scope), [resource](#resource), [partial prefix](#partial-prefix), [acting-on-behalf-of attestation](#acting-on-behalf-of-attestation), [member](#member), [standard constraint](#standard-constraint), [type-pattern constraint](#type-pattern-constraint), [glob_match](#globmatch), [subject](#subject), [merge](#merge)

<a id="pattern-constraint"></a>
### pattern constraint

*Also:* `system/type/constraint/pattern`

*(EXTENSION-TYPE)* A string value must match an RE2 regular expression in full, as if anchored at both ends. Implementations must use RE2 or another linear-time engine. — **Home:** TYPE §4.3.
*Not to be confused with:* Not a path or scope pattern, and not a partial (search) match: the whole string must match.

*See also:* [pattern](#pattern), [standard constraint](#standard-constraint)

<a id="pattern-specificity"></a>
### pattern specificity

*Also:* literal segment, segment depth, pattern families

*(EXTENSION-HISTORY)* How the history extension picks one configuration when several patterns match a path: most literal (non-wildcard) segments first, then greatest total segment depth, then lowest byte order of the canonical pattern — compared as an ordered tuple, never by the order configurations are listed. — **Home:** HISTORY §2.2, §6.2.

*See also:* [pattern](#pattern), [history-enabled path](#history-enabled-path), [`canonicalize_pattern`](#canonicalizepattern)

<a id="peer"></a>
### peer

*Also:* peers, local peer, remote peer

*(core)* A participant in the protocol, named by its peer id, that holds the authoritative data under its own namespace `/{peer_id}/...` and a local view of other peers' data. No sentence defines the word; the facts are stated in the path and identity model. — **Home:** core §1.4. ***Definition owed.***
*Not to be confused with:* Not a symmetric node in a peer-to-peer overlay with shared state: no peer holds the whole tree, and each peer is the authority only for its own namespace.

*See also:* [peer id](#peer-id), [local view](#local-view), [namespace](#namespace), [grant](#grant), [peer-relative](#peer-relative), [peer-owner capability](#peer-owner-capability), [`peers`](#peers)

<a id="peer-as-shipped"></a>
### peer as shipped

*Also:* peer-as-shipped, conformance scope

*(core)* The unit conformance is judged on: a peer's floor obligations are met by the peer as delivered to operators, so a requirement satisfied in an SDK binding layer counts if the shipped peer has it. — **Home:** core §6.9a.3.
*Not to be confused with:* Not a statement about a library or component in isolation.

*See also:* [conformance](#conformance), [floor](#floor), [peer-owner capability](#peer-owner-capability)

<a id="peer-graph"></a>
### peer graph

*Also:* identity graph

*(EXTENSION-IDENTITY)* The identity extension's view of peers: peers and quorums are nodes and certs are directed edges between them. A peer's function in an identity comes from its position in this graph, not from anything stored on the peer. — **Home:** IDENTITY §2.

*See also:* [identity](#identity), [function](#function), [cert](#cert), [quorum](#quorum)

<a id="peer-id"></a>
### peer id

*Also:* PeerID, `system/peer-id`, peer-id, peer_id, string that names a peer, system/peer-id

1. *(core)* The string that names a peer: the Base58 encoding of its key type, hash type and digest, derived from the public key alone, with one canonical form per key type. It is the first segment of every absolute path and is stable unless the peer's key changes. — **Home:** core §1.5; core §1.4. ***Definition owed.***
   *Not to be confused with:* Not the identity entity's content hash, which is a different value written as `{peer_id_hex}`.

2. *(core)* The string that names a peer: Base58 of `varint(key_type) || varint(hash_type) || digest`, derived from the peer's public key. It is the first segment of every absolute path. — **Home:** core §1.5; core §2.8; core §7.4.
   *Not to be confused with:* Not the content hash of the `system/peer` entity: that hash is computed from the public key and key type, and the peer id does not contribute to it.

*See also:* [peer](#peer), [varint](#varint), [content hash](#content-hash), [path](#path), [{peer_id_hex}](#peeridhex), [system/peer-id](#system-peer-id)

<a id="peer-config"></a>
### peer-config

*Also:* peer_config, system/identity/peer-config

*(EXTENSION-IDENTITY)* The `system/identity/peer-config` record each agent keeps for itself: the quorum it trusts, what the controller may do on this peer, and its bindings. It is the peer's trust anchor and its stored authority, written only by `configure`. — **Home:** IDENTITY §3.2.
*Not to be confused with:* Not shared configuration: each agent has its own, and peer-configs never share state across identities.

*See also:* [trusts_quorum](#trustsquorum), [stored authority](#stored-authority), [identity-binding](#identity-binding)

<a id="peer-issued"></a>
### peer-issued

*Also:* peer_issued, peer_issued:{registry_peer_id}, peer-issued backend, peer_issued.resolve, verified binding

*(EXTENSION-REGISTRY)* The backend, binding kind and trust-anchor variant for names a remote registry peer has signed. The resolver accepts a binding only if it is signed by the registry peer id it has pinned, names the queried name, carries a finite ttl, is unexpired and is unrevoked; the reads themselves are ordinary tree and content reads that do not depend on how the registry is reached. — **Home:** REGISTRY §6a, §6a.4.

*See also:* [registry](#registry), [pin](#pin), [association check](#association-check), [transport-agnostic reads](#transport-agnostic-reads), [ttl](#ttl), [trust anchor](#trust-anchor)

<a id="peer-level-write"></a>
### peer-level write

*Also:* peer-level writes, peer-root dispatch, peer's own acts

*(core)* A write to the entity tree made outside the handler dispatch chain, by the peer acting as tree owner; it bypasses capability verification. A dispatch the peer makes this way is a peer-root dispatch, which runs no handler-level check. — **Home:** core §6.8.
*Not to be confused with:* Not a privileged mode a caller can request: it is the peer's own code, never a remote request.

*See also:* [dispatch](#dispatch), [peer-owner capability](#peer-owner-capability)

<a id="peer-owner"></a>
### peer-owner

*Also:* peer owner, peer-owner authority, peer-owner code, peer-owner ceremony

*(EXTENSION-ROLE)* Whoever runs the peer process and holds the peer object: it writes the tree directly at L0, provisions startup-time role capabilities, and is the authority when no caller capability exists. The text does not say whether it is a person or code. — **Home:** ROLE §4.5. ***Definition owed.***
*Not to be confused with:* Not the same thing as the peer-owner capability, which is a capability artifact.

*See also:* [peer-owner capability](#peer-owner-capability), [L0 / L1](#l0-l1), [startup-time derivation](#startup-time-derivation)

<a id="peer-owner-capability"></a>
### peer-owner capability

*Also:* owner cap, owner capability

*(core)* The root capability a peer holds over its own namespace `/{peer_id}/*`, established at initialization; every other grant on that peer attenuates from it. — **Home:** core §6.9a.
*Not to be confused with:* Not an operator account or superuser login: it is a capability artifact, in one of two shapes (core §6.9a.0).

*See also:* [capability](#capability), [attenuation](#attenuation), [peer as shipped](#peer-as-shipped), [namespace](#namespace), [peer-owner](#peer-owner)

<a id="peer-relative"></a>
### peer-relative

*Also:* peer-relative path, peer-relative URI, peer-relative form

1. *(core)* Of a path: one with no leading `/`, whatever its first segment; it means the same path under the local peer's namespace. Whether a path is absolute is decided by the leading `/` alone. — **Home:** core §1.4.
   *Not to be confused with:* Not a relative path in the filesystem sense (`./`, `../` are reserved and refused); it is notation for an absolute path under the local peer.

2. *(core)* Of a URI: one with no `entity://` prefix, implicitly scoped to the local peer, as opposed to a fully qualified URI. — **Home:** core §1.4.

*See also:* [path](#path), [qualify (a path)](#qualify-a-path), [absolute path](#absolute-path), [reserved](#reserved)

<a id="peer-root-dispatch"></a>
### peer-root dispatch

*Also:* peer-root

*(core)* A dispatch made by the peer itself acting as owner of its tree. The handler-level authority check does not apply to it: the capability it carries is informational. — **Home:** core §6.8. ***Definition owed.***
*Not to be confused with:* Not a dispatch to the root path `/`: it names who is acting (the peer as tree owner), not which path is addressed.

*See also:* [peer-level write](#peer-level-write), [write authorization](#write-authorization)

<a id="per-path-base"></a>
### per-path base

*(EXTENSION-REVISION)* Of a [frontier](#frontier): the writes to the path that every member of the frontier descends from and that no other such write descends from. The field merge runs only where it has one member. — **Home:** REVISION §3.5, §5.2.

<a id="peeridhex"></a>
### `{peer_id_hex}`

*Also:* floor-format identity hash, peer_id_hex

1. *(core)* A path segment holding the lowercase hex of a peer's identity entity's content hash, used in paths under `system/peer/transport/` and in policy-entry keys. — **Home:** core §3.13.
   *Not to be confused with:* Not the Base58 peer ID: it is the hex of the identity entity's hash.

2. *(EXTENSION-ROLE)* In role paths, template substitutions and the `grantee` it mirrors: the identity entity's hash computed under the SHA-256 floor whatever the peer's home format, so it is always 66 hex characters starting `00` and every peer computes the same value for every other. — **Home:** ROLE §3.1.

*See also:* [system/peer](#system-peer), [peer id](#peer-id)

<a id="peers"></a>
### `peers`

*Also:* grant dimension

*(core)* The field of a grant entry that scopes which peers the grant may be used against on an outbound sub-dispatch. Absent means the local peer only. — **Home:** core §6.3; core §1.4.
*Not to be confused with:* Not a list of peers allowed to call in, and not the peer id that prefixes a path in `resources`; those are a different concern.

*See also:* [peer](#peer)

<a id="pending-delivery"></a>
### pending delivery

*Also:* pending-delivery, system/network/pending-delivery, outbound queue, outbox, system/outbound/, pending_count, queue limits

*(EXTENSION-NETWORK)* An EXECUTE addressed to a disconnected remote peer, stored as an entity at system/outbound/{peer_id}/{sequence} and delivered in sequence order when the peer reconnects. Expired entries are discarded at drain, and implementations should limit queue size and age. — **Home:** NETWORK §8.
*Not to be confused with:* Not a relay mailbox: it is drained only over a session this peer itself re-establishes with the target.

*See also:* [outbound dispatch](#outbound-dispatch), [drain](#drain)

<a id="pending-binding"></a>
### pending-binding

*Also:* pending, pending_hash, pending head, by-request pointer, pending_review

*(EXTENSION-REGISTRY)* The record a live registry stores when a `register-request` is queued for manual review: an immutable body holding the request's name, target, transports, requested ttl, queue time and a status of `pending_review`, `approved` or `denied`, plus a by-request pointer naming the current head for each (target peer id, name) pair. The 202 response's `pending_hash` is this stored body's content hash, not the hash of the request sent. — **Home:** REGISTRY §6a.9, §6a.9.3.
*Not to be confused with:* Not a reservation: if someone else binds the name before approval, approval is refused `409 name_taken`.

*See also:* [register-request](#register-request), [two-layer storage](#two-layer-storage), [supersedes chain](#supersedes-chain), [issuer policy](#issuer-policy)

<a id="per-member-individual-sharing"></a>
### per-member individual sharing

*(EXTENSION-GROUP)* The required way a federation's partnership group learns its members' agents: each member publishes their own agent certificates to the partnership in the per-relationship publication mode, choosing what to expose. — **Home:** GROUP §7.4.

*See also:* [bulk attestation sync](#bulk-attestation-sync), [federation](#federation), [publication mode](#publication-mode)

<a id="per-occurrence-addressing"></a>
### per-occurrence addressing

*Also:* content-addressed idempotency, sibling-path coexistence, {marker_hash}

*(EXTENSION-CONTINUATION)* Chain-error markers end their path in the marker's own content hash, so each distinct failure lands at its own path and the tree records every occurrence; re-binding byte-identical content at the same path is a no-op. — **Home:** CONTINUATION §3.10.1.

*See also:* [chain-error marker](#chain-error-marker), [timestamp-capture discipline](#timestamp-capture-discipline), [dedup](#dedup)

<a id="per-peer-set"></a>
### per-peer set

*Also:* four per-peer entities, per-peer entities

*(EXTENSION-NETWORK)* The four entities the outbound dispatcher reads for one remote peer: the session state entity, the connection record, the transport profiles, and the peer status entity. Each answers one dispatch question. — **Home:** NETWORK §6.6. ***Definition owed.***

*See also:* [session state entity](#session-state-entity), [transport profile](#transport-profile), [system/peer/status](#system-peer-status)

<a id="per-result-capability-filtering"></a>
### per-result capability filtering

*Also:* capability filtering, result invariants, capability-filtered

*(EXTENSION-QUERY)* Checking every candidate result of a query against the caller's capability and the query handler's serve bound before returning it. `path_prefix` only limits the scan; this check decides visibility, and counts and pages are computed after it. — **Home:** QUERY §4.1.
*Not to be confused with:* Not a post-hoc redaction: an entity outside the caller's scope must be indistinguishable from one that does not exist.

*See also:* [listing filter](#listing-filter), [total](#total)

<a id="per-subscription-ordering"></a>
### per-subscription ordering

*Also:* cross-subscription ordering, shard by subscription_id

*(EXTENSION-SUBSCRIPTION)* Within one subscription, notifications arrive in the order the changes were committed at the publisher. Across different subscriptions there is no order guarantee, so an implementation may deliver them in parallel (for example sharded by subscription id). — **Home:** SUBSCRIPTION §5.2.

*See also:* [subscription](#subscription), [gap detection](#gap-detection), [K](#k)

<a id="person-s-act"></a>
### person's act

*Also:* the person's act, person act, by the person's act

*(application conventions)* Something the person did, as opposed to something a host or app did on its own: placing a file, combining two folders, accepting a share. It is a surface's word for consent. Not a term of the core or the extensions. — **Home:** none in the landed specifications. ***Definition owed.***
*Not to be confused with:* Not an operation. A person's act reaches the system only as an operation dispatched under a capability, a parameter set on it, or a policy entry a granter writes, and a rule names which of those it is. Pitfall: a rule written as *only by the person's act* cannot be checked by any peer, and it hides the real rule (*the caller chose this parameter*, *the granter wrote this entry*).

*See also:* [grantee](#grantee)

<a id="pin"></a>
### pin

*Also:* pinned, pinned binding, pinned_bindings, verification pin, pinned trust root, synthesized result, pin carve-out

*(EXTENSION-REGISTRY)* Of a registry: to configure, in the resolver configuration, the registry peer id whose key a peer-issued backend accepts. That peer id is the pinned trust root; pinning the key does not pin the host that serves the bytes. — **Home:** REGISTRY §6a.2, §6a.1a.
*Not to be confused with:* Close to TLS key pinning, but what is pinned is a peer id from which the key is derived, not a certificate.

*See also:* [pin-bindings](#pin-bindings), [out-of-band](#out-of-band), [resolver-config](#resolver-config), [peer-issued](#peer-issued), [resolver ceiling](#resolver-ceiling), [pinned binding](#pinned-binding), [verification pin](#verification-pin)

<a id="pin-bindings"></a>
### `pin-bindings`

*(EXTENSION-REGISTRY)* The operation name that the `registry-pin` capability carries. It is never dispatched: it exists only so a grant can say whether its holder may change the pins, and it is checked when `set-resolver-config` changes `pinned_bindings`. — **Home:** REGISTRY §4.3.1.
*Not to be confused with:* Not a callable operation: a peer must reject it as an EXECUTE operation.

*See also:* [pin](#pin), [resolver-config](#resolver-config), [capability](#capability), [operation](#operation)

<a id="ping"></a>
### ping

*Also:* connect:ping, system/network/ping, pong, system/network/pong

*(EXTENSION-NETWORK)* In the network extension: the keepalive request, a connect:ping carrying system/network/ping, answered with a system/network/pong that echoes its timestamp and sequence. Every end that implements the extension must answer each ping it receives, and needs no capability to do so. — **Home:** NETWORK §5.0.
*Not to be confused with:* Not an ICMP or WebSocket ping frame: it is an ordinary EXECUTE exchange, and transport-level pings do not replace it. Not a core operation either: the core names ping only as an example of a keepalive.

*See also:* [keepalive](#keepalive), [miss (keepalive)](#miss-keepalive), [suspect](#suspect)

<a id="pinned-binding"></a>
### pinned binding

*(EXTENSION-REGISTRY)* An entry in the resolver configuration's `pinned_bindings` that maps a name to a peer id. It is checked first, before the name-shape filter and the resolver ceiling, and answers with a synthesized result whose trust anchor is `out_of_band` and whose ttl is null. A write that changes the pins needs the `registry-pin` capability. — **Home:** REGISTRY §4.1, §4.1.2, §4.3.

*See also:* [pin](#pin)

<a id="pipeline"></a>
### pipeline

*Also:* pipelined, pipeline behind authenticate

*(core)* To send EXECUTEs immediately after `authenticate`, before the session is established. Before establishment the responder accepts only `authenticate` and what is pipelined behind it; if `authenticate` is refused those EXECUTEs are discarded. — **Home:** core §4.1; core §4.2. ***Definition owed.***
*Not to be confused with:* Not HTTP pipelining or a processing pipeline: it concerns only requests sent ahead of session establishment.

*See also:* [authenticate](#authenticate), [session](#session), [responder](#responder)

<a id="placement-identity"></a>
### placement identity

*Also:* put_by, put_by_mismatch

*(EXTENSION-RELAY)* What `put_by` on a store entry records: the authenticated session peer that placed the entry, which the relay sets or checks from the connection. It supports abuse attribution, rate limits and cleanup, and is never a claim of authorship; the author is whoever signed the inner envelope. — **Home:** RELAY §3.2.
*Not to be confused with:* Not the author: on a fallback store `put_by` is the relay while the author is the originator.

*See also:* [store-entry](#store-entry), [inner envelope](#inner-envelope), [originator](#originator)

<a id="policy-entry"></a>
### policy entry

*Also:* policy table, policy-entry, policy, system/capability/policy

*(core)* A configuration entity at `system/capability/policy/{peer_pattern}` that the capability handler consults to decide what grants to issue to a caller. Its path segment names which remote peer's calls it applies to (hex hash form, Base58 peer id, or `default`). — **Home:** core §6.2.
*Not to be confused with:* Not an access-control list consulted at each request: policy decides what is minted; the minted token is what is checked.

*See also:* [grant](#grant), [capability](#capability), [resolve / resolution](#resolve-resolution), [removal](#removal), [peer id](#peer-id)

<a id="poll-fallback"></a>
### poll-fallback

*Also:* pollable_client, delivery_mode: poll

*(EXTENSION-NETWORK)* Delivery to a target that can neither listen nor hold a duplex socket: the source queues the message at a path it hosts, and the target fetches it with TREE_GET. It is reserved for a later phase and not specified in this version. — **Home:** NETWORK §6.5.1b.
*Not to be confused with:* The reverse of the usual inbox model, in which the target hosts the inbox.

*See also:* [reachability class](#reachability-class), [pending delivery](#pending-delivery)

<a id="portable"></a>
### portable

*Also:* portable expression, non-portable

1. *(EXTENSION-COMPUTE)* Of an expression: installable under any tree prefix on any peer, because it reaches its data and helpers by paths relative to the subgraph root. An expression using absolute paths is not portable. — **Home:** COMPUTE §2.1.

2. *(EXTENSION-COMPUTE)* Of an expression: one that evaluates on every conformant implementation, including those offering only the minimum hash resolution, because it reaches entities by path rather than by hash. — **Home:** COMPUTE §4.2. ***Definition owed.***

*See also:* [relative path](#relative-path), [tier](#tier), [encountered-during-read](#encountered-during-read)

<a id="positional-authority"></a>
### positional authority

*Also:* authority positions, three authority positions, loose profile, self-description, the peer's own claim

*(EXTENSION-NETWORK)* A transport profile speaks for the peer it names only when read at its own path in that peer's namespace, walked from that peer's signed root, or covered by a verified transport set. A profile obtained any other way (a 'loose' one) carries no authority, whatever its peer_id field says. — **Home:** NETWORK §6.5.1a.
*Not to be confused with:* Not authority conferred by whoever served the profile, nor by the profile's own peer_id field, which is self-description: position or a signature confers it.

*See also:* [transport profile](#transport-profile), [transport set](#transport-set), [signed root](#signed-root), [local view](#local-view)

<a id="post-state-conformance"></a>
### post-state conformance

*Also:* post-state

*(EXTENSION-GROUP)* Judging a bootstrap operation correct by the records it leaves in the tree rather than by the messages it exchanged. — **Home:** GROUP §6.2.

*See also:* [bootstrap exemption](#bootstrap-exemption), [form](#form), [conformance](#conformance)

<a id="pre-admission-refusal"></a>
### pre-admission refusal

*Also:* pre-admission

*(core)* The refusal of an inbound frame before it becomes an admitted request. It is still answered with a signed, coded frame; a refusal at the receive boundary carries no `request`. — **Home:** core §4.11.
*Not to be confused with:* Not a silent drop: a coded frame is mandatory (inside a session).

*See also:* [refusal](#refusal), [receive boundary](#receive-boundary), [admission](#admission), [request](#request)

<a id="pre-authorization"></a>
### pre-authorization

*Also:* one dispatch special case, pre-authorized, pre-authorized connect path

*(core)* Operations on `system/protocol/connect` carry no `author` and no `capability`, and run neither the permission check nor grant resolution, because they are the session's own. Connection pre-authorization is the sole dispatch special case. — **Home:** core §4.2; core §6.5.
*Not to be confused with:* Not an authorization granted in advance to a caller.

*See also:* [session](#session), [authenticate](#authenticate), [dispatch](#dispatch)

<a id="precede"></a>
### precede

*Also:* precedes, bootstrap-with-precedes

*(EXTENSION-REGISTRY)* A pre-cached binding entity a distribution ships for the names it curates, so a new peer can resolve them offline. It is verified exactly like a fetched binding; only the read comes from the local store instead of the wire. — **Home:** REGISTRY §7.1, §6a.4.
*Not to be confused with:* Not the verb 'to precede' and not an ordering relation: a precede is a stored binding.

*See also:* [peer-issued](#peer-issued), [resolver-config](#resolver-config), [swap discipline](#swap-discipline)

<a id="predecessor"></a>
### predecessor

1. *(EXTENSION-NETWORK)* On a transport set: an optional bare hash of the previous set. It is a convenience only and must not be used or documented as a continuity check, because its absence is a legal first publish. — **Home:** NETWORK §6.5.1c.
   *Not to be confused with:* Not a hash chain consumers can verify.

2. *(EXTENSION-NETWORK)* On a republished signed root: the prior published-root's content hash, which a publisher advertising signed_pointer must carry once one exists. — **Home:** NETWORK §6.5.6.

*See also:* [transport set](#transport-set), [seq](#seq)

<a id="prefer-relay-memo"></a>
### prefer-relay memo

*(EXTENSION-NETWORK)* Local state a peer may keep for a peer whose traversal has failed, so later reconnects skip the live-establishment seam. Like the observed address it is session-scoped and must not be published as a durable profile or written as the connection's address. — **Home:** NETWORK §10.3. ***Definition owed.***

*See also:* [session-scoped](#session-scoped), [symmetric NAT](#symmetric-nat), [seam](#seam)

<a id="prefix"></a>
### prefix

*Also:* configured prefix, mount point, per-prefix metadata, prefix (and prefix hash), prefix scope, prefix-scoped versioning, prefix_hash, remote_prefix

1. *(EXTENSION-REVISION)* Of a revision configuration: the absolute path of the subtree it versions. It is the unit of versioning: each prefix has its own version DAG, head, branches, tags and configuration. Input without a leading `/` is resolved to the local peer's namespace first. — **Home:** REVISION §1.2.
   *Not to be confused with:* Not part of a version's identity: the same version entry can be used at any prefix, so one history can appear at two locations.

2. *(EXTENSION-TREE)* Of `snapshot`, `extract` and `merge`: a request parameter naming the subtree whose bindings are taken; keys are made relative to it. It is not stored in the snapshot. The empty prefix means the whole tree; any other must end with `/`. — **Home:** TREE §3.1.

3. *(EXTENSION-TREE)* Of a tracking config: the subtree a tracked root is kept for. It must end with `/`; `/` means the universal tree and the empty string is not valid. — **Home:** TREE §3.4.1a. ***Definition owed.***

4. *(EXTENSION-TREE)* Of a published root: the required field naming what its keys are relative to and bounding what the trie may contain; it is an upper limit, not a promise of completeness. — **Home:** TREE §3.3a.

5. *(EXTENSION-REVISION)* The absolute path of the subtree a revision configuration versions. It is the unit of versioning: each prefix has its own version DAG, head, branches, tags and configuration; input without a leading `/` is resolved to the local peer's namespace first. — **Home:** REVISION §1.2.
   *Not to be confused with:* Not part of a version's identity: the same version entry can be used at any prefix, so one history can appear at two locations.

6. *(EXTENSION-REVISION)* `prefix_hash(prefix)`, written `{H}`: the hex content hash of the absolute prefix path, always computed with ECFv1-SHA-256 whatever the peer's home format. It names the subtree `system/revision/{H}/` that holds that prefix's head, branches, tags, conflicts, remotes and configuration. — **Home:** REVISION §3.1.
   *Not to be confused with:* Not the hash of the prefix's content: it hashes the path string, so it does not change when the data changes.

*See also:* [absolute_prefix](#absoluteprefix), [prefix-relative key](#prefix-relative-key), [tracked root](#tracked-root), [published root](#published-root), [universal tree](#universal-tree), [prefix_hash](#prefixhash), [nested prefix](#nested-prefix)

<a id="prefix-alignment"></a>
### prefix alignment

*(core)* The naming rule that each domain uses one name for its handler pattern, its type prefix and its data prefix, so that dispatch routing, grant authorization and resource scoping line up. — **Home:** core §1.9.

*See also:* [namespace](#namespace)

<a id="prefix-relative-key"></a>
### prefix-relative key

*(core)* A key returned relative to a prefix (snapshot binding keys, diff keys, child names in a listing). It is a structural key within a subtree, not a path; every other path in a result is absolute. — **Home:** core §1.4.
*Not to be confused with:* Not a peer-relative path: it is not qualified with the local peer id.

*See also:* [path](#path), [peer-relative](#peer-relative), [tree](#tree)

<a id="prefixhash"></a>
### prefix_hash

*Also:* {H}

*(EXTENSION-REVISION)* Written `{H}`: the hex-encoded content hash of a prefix's absolute path, always computed with ECFv1-SHA-256 whatever the peer's home format. It names the subtree `system/revision/{H}/` that holds that prefix's head, branches, tags, conflicts, remotes and configuration. — **Home:** REVISION §3.1.
*Not to be confused with:* Not the hash of the prefix's content: it hashes the path string, so it does not change when the data changes.

*See also:* [prefix](#prefix), [home format](#home-format), [remote-tracking pointer](#remote-tracking-pointer)

<a id="presence-oracle"></a>
### presence oracle

*(EXTENSION-NETWORK)* A response difference that lets a requester learn whether something exists without being allowed to read it. Serving mode prevents it by answering out-of-scope and not-held requests with an identical 404. — **Home:** NETWORK §6.5.6. ***Definition owed.***

*See also:* [serve_scope](#servescope), [serving mode](#serving-mode)

<a id="presented"></a>
### presented

*Also:* presented capability

*(core)* Of a capability in a request: carried in the request. A capability named only by hash and not carried is not presented. The presented capability is the one the dispatch check verifies against the request's target, and a mint at a caller's request is bounded by it. — **Home:** core §6.5, §5.5a, §6.2. ***Definition owed.***
*Not to be confused with:* Not the propagated `caller_capability` ([caller](#caller), sense 2), which travels unchanged down a chain for attribution. At a first-hop dispatch the two are the same value; when a handler is reached by sub-dispatch they differ.

*See also:* [capability](#capability), [replay](#replay), [sub-dispatch](#sub-dispatch), [presented credential](#presented-credential), [mint](#mint)

<a id="presented-credential"></a>
### presented credential

*Also:* presented authority

*(core)* On an outbound sub-dispatch, a capability minted by the target peer naming this peer as grantee, distinct from the propagated `caller_capability`. It relaxes the handler grant's `peers` dimension only, and is evaluated in the target's frame. — **Home:** core §1.4.
*Not to be confused with:* Not the caller's capability passed along; that one is propagated, and is attribution only.

*See also:* [presented](#presented)

<a id="primary-role"></a>
### primary role

*(EXTENSION-GROUP)* The single role a member entry records for its member; further roles in the group are role assignments, and neither is derived from the other. — **Home:** GROUP §3.3.

*See also:* [member](#member), [role](#role), [change_role](#changerole)

<a id="primitive-type"></a>
### primitive type

*Also:* primitive, primitive/any, primitive/null

*(NTS)* One of the eight foundational value types (`primitive/string`, `bytes`, `uint`, `int`, `float`, `bool`, `null`, `any`), each validated by its CBOR major type. `primitive/any` accepts any value. — **Home:** NTS §3.1; core §2.4.
*Not to be confused with:* Not the 'substrate primitive' sense used for extensions such as attestation or quorum.

*See also:* [type](#type), [CBOR](#cbor)

<a id="primordial"></a>
### primordial

*(NTS)* Said of bare `entity`: it is bootstrapped together with the type system as one structure, before any namespacing, and so is not one of the 14 numbered bootstrap types. — **Home:** NTS §4.4; NTS §2.7.1.

*See also:* [entity](#entity), [bootstrap](#bootstrap), [type](#type)

<a id="principal"></a>
### principal

*(core)* The party whose authority an access exercises: a caller whose capability was verified, or a principal who armed a standing capability for a handler to use. — **Home:** core §6.8. ***Definition owed.***
*Not to be confused with:* Not a user account or login identity in the OS sense.

*See also:* [caller](#caller), [capability](#capability), [serve bound](#serve-bound), [standing capability](#standing-capability)

<a id="priority"></a>
### priority

1. *(EXTENSION-REGISTRY)* On a resolver-chain entry: the order in which eligible backends are consulted, lowest first. It is the only precedence in resolution; the order of the name-shape rules carries none. — **Home:** REGISTRY §4.

2. *(EXTENSION-REGISTRY)* On a service-advertisement pool member: a tier, not a weight. For signaling a peer takes the lowest tier present and rendezvous-hashes within it; for data and inbox relays it is failover order, lowest first; for reflectors it is only a preference. — **Home:** REGISTRY §3b.2, §3b.3.
   *Not to be confused with:* Not a load-balancing weight.

*See also:* [resolver-config](#resolver-config), [service advertisement](#service-advertisement), [rendezvous hash](#rendezvous-hash)

<a id="processattestation"></a>
### process_attestation

*(EXTENSION-IDENTITY)* The identity operation through which every identity attestation entering the local tree passes, from whatever source: it verifies the attestation in full, and only then runs the side-effect handlers for its kind and function. — **Home:** IDENTITY §6.

*See also:* [side-effect handler](#side-effect-handler), [arrival](#arrival), [reader](#reader)

<a id="processing-layer"></a>
### processing layer

*(CBOR)* The layer above encoding and validation where a field's declared default is applied. Defaults never change encoding or hashing: an absent field stays absent on the wire. — **Home:** CBOR §7.6.2; NTS §7.2. ***Definition owed.***

*See also:* [default](#default)

<a id="profile-selection"></a>
### profile selection

*Also:* candidate list, profile-id

*(EXTENSION-NETWORK)* How a consumer orders a peer's transport profiles: by priority ascending (lower is preferred, default 100, and the reserved profile-id primary defaults to 0), then by profile-id, which is the last path segment, in lexical order. It tries each in turn until one connects. — **Home:** NETWORK §6.5.1a.
*Not to be confused with:* Not a list of reachability candidates: the candidate list here is of durable transport profiles.

*See also:* [transport profile](#transport-profile), [reachability class](#reachability-class)

<a id="prologue"></a>
### prologue

*(channel)* In the `ecs` channel binding, the bytes fed into the handshake hash before it starts: a fixed label followed by the initiator's offer, so a tampered offer makes the handshake fail. — **Home:** CHANNEL-ECS §2.

*See also:* [channel binding](#channel-binding), [session](#session)

<a id="proof-of-possession"></a>
### proof of possession

*(core)* Step 2 of `authenticate`: a signature over the session proof that verifies against the presented public key, showing the initiator holds the matching private key. Its failures are `401`. — **Home:** core §4.6.
*Not to be confused with:* Not by itself proof of identity: identity binding (step 3) is a separate check that the key matches the claimed peer id.

*See also:* [authenticate](#authenticate), [session proof](#session-proof), [signature](#signature)

<a id="protocol-message"></a>
### protocol message

*(core)* An EXECUTE or EXECUTE_RESPONSE, the only two wire message types. — **Home:** core §3.3. ***Definition owed.***

<a id="protocol-type"></a>
### protocol type

*Also:* protocol entity, protocol-level type

*(NTS)* One of the types under `system/protocol/*` that define the `data` of each protocol message. The entities a protocol field needs (capabilities, identities, signatures, chains) travel in `included`. — **Home:** NTS §9; core §3.1. ***Definition owed.***

*See also:* [protocol message](#protocol-message), [included](#included), [envelope](#envelope)

<a id="protocol-version-identifier"></a>
### protocol version identifier

*Also:* protocols

*(core)* A string naming a protocol version, carried in `protocols` and intersected during negotiation. The one value defined is `entity-core/1.0`. — **Home:** core §8.4; core §4.5.
*Not to be confused with:* Not the specification's document version number.

*See also:* [hello](#hello), [envelope](#envelope), [included](#included)

<a id="prune"></a>
### prune

*Also:* prune_history, retention boundary, oldest retained entry

*(EXTENSION-HISTORY)* In history: finding the oldest transition max_depth retains, so that older ones are no longer held by the history and may be collected like any unreferenced content. Nothing is rewritten and the head is not moved; a peer that collects nothing is conformant. — **Home:** HISTORY §3.3.
*Not to be confused with:* Not deleting or truncating the chain: it only stops holding older entries.

*See also:* [transition chain](#transition-chain), [head pointer](#head-pointer)

<a id="public-by-convention"></a>
### public-by-convention

*(EXTENSION-REVISION)* A label the revision extension gives its version entries and the head, branch and tag pointers: they are content-addressed and designed to travel between peers. — **Home:** REVISION §12. ***Definition owed.***
*Not to be confused with:* Not an exemption from the capability check.

*See also:* [capability-controlled](#capability-controlled)

<a id="publication-mode"></a>
### publication mode

*Also:* publication modes

*(EXTENSION-IDENTITY)* Where an agent cert is stored, which sets its audience: internal (the identity's agents only, the default), public (all contacts via the registry), per-relationship (one named contact), or embedded (inside a capability envelope, no tree path). — **Home:** IDENTITY §4.2a.

*See also:* [attestation](#attestation)

<a id="publish-a-type"></a>
### publish (a type)

*Also:* publish, published

*(core)* For a type, to be published means a `system/type` entity bound in the tree at `system/type/{name}`, readable with `system/tree:get`. — **Home:** core §9.5.
*Not to be confused with:* Not a release or an announcement to other peers.

*See also:* [type](#type), [tree](#tree), [conformance profile](#conformance-profile)

<a id="publishattestation"></a>
### publish_attestation

*(EXTENSION-IDENTITY)* The identity operation that moves an agent cert from one mode to another (internal, public, per-relationship): it binds the cert at the new mode's path and unbinds the old one. The content hash does not change. — **Home:** IDENTITY §6.0d.
*Not to be confused with:* Not 'publish' in the quorum-publish sense, and not a broadcast: it changes where the cert is bound.

*See also:* [mode](#mode), [recovery_signal](#recoverysignal), [quorum-publish](#quorum-publish)

<a id="published-root"></a>
### published root

*Also:* system/peer/published-root

*(EXTENSION-TREE)* A signed, mutable pointer to a trie root that a publisher commits to serving, bound at `/{peer_id}/system/peer/published-root`. It carries the root hash, the required `prefix`, a `seq` that must rise on each republish, `published_at`, and the previous root's hash. — **Home:** TREE §3.3a.
*Not to be confused with:* Not proof of freshness: `published_at` only bounds the artifact's age, and a withheld newer root looks identical. Not core 'signed root' (the signed part of a request).

*See also:* [publisher](#publisher), [origin](#origin), [consumer](#consumer), [negative scoping](#negative-scoping), [walk](#walk), [prefix](#prefix), [freshness](#freshness)

<a id="published-set"></a>
### published-set

*Also:* content-face, content-only mirror, published set, tree-face

*(EXTENSION-NETWORK)* A content hash is served only if it is bound under a published content namespace or within the closure of a published subtree. The same scope gates both which tree paths and which hashes are answered. — **Home:** NETWORK §6.5.6.

*See also:* [published-set](#published-set)

<a id="publisher"></a>
### publisher

*Also:* publisher peer

1. *(EXTENSION-NETWORK)* The peer whose tree, content or transport set is being made available for others to fetch; with an http-poll profile, the peer that uploaded its tree and content to a static HTTP origin. The origin (the host serving the files) is a separate party, and a consumer cannot tell an origin withholding newer data from a publisher that has not republished. — **Home:** NETWORK §6.5.3. ***Definition owed.***

2. *(EXTENSION-TREE)* The peer that builds, signs and republishes a published root and commits to serving it. It chooses what to put in the root and may serve different subsets to different audiences. — **Home:** TREE §3.3a. ***Definition owed.***

*See also:* [signed_pointer](#signedpointer), [serving mode](#serving-mode), [published root](#published-root), [origin](#origin), [consumer](#consumer)

<a id="pull"></a>
### pull

*(EXTENSION-REVISION)* The convenience operation that runs `fetch`, then fetches the entities it needs by walking the trie, then `merge`, as one call. A remote with no versions at the prefix is a result, not an error: 200 with status `remote_empty`. — **Home:** REVISION §4.4.8.

*See also:* [fetch](#fetch), [merge](#merge), [push](#push), [transfer protocol](#transfer-protocol)

<a id="punch"></a>
### punch

*Also:* hole punch, punched connection

*(EXTENSION-SIGNALING)* The choreography by which two peers behind NAT exchange candidates through a carrier, agree a firing time, and dial each other simultaneously so that each outbound packet opens its own NAT mapping. On failure the peer falls back to a relay. — **Home:** SIGNALING §7.1. ***Definition owed.***

*See also:* [punch](#punch)

<a id="punched-connection"></a>
### punched connection

*(EXTENSION-NETWORK)* A live connection obtained by NAT traversal through the live-establishment seam. It is treated as an ordinary full-duplex transport: it must provide reliable ordered stream semantics, must run keepalive so the NAT mapping stays open, and must never be published as a durable transport profile. — **Home:** NETWORK §10.3.
*Not to be confused with:* Not a new transport type.

*See also:* [seam](#seam), [NAT mapping](#nat-mapping), [keepalive](#keepalive), [transport profile](#transport-profile)

<a id="pure"></a>
### pure

*Also:* purity

*(EXTENSION-COMPUTE)* Of a compute expression: one that, given identical inputs, must give an identical result on any peer at any time. An expression is pure when it and every sub-expression is; a tree lookup and a handler dispatch are impure, and only pure expressions may be memoized. — **Home:** COMPUTE §6.1.
*Not to be confused with:* Not 'reads nothing': compute/lookup/hash reads the content store and is pure, because a hash names immutable content.

*See also:* [memoization](#memoization)

<a id="pure-body-rehash"></a>
### pure-body rehash

*(EXTENSION-NETWORK)* The check a consumer applies to a CONTENT_GET response: hash the response body exactly as received and accept it only if it equals the requested content hash. The body therefore has to be the entity's bare {type, data} encoding. — **Home:** NETWORK §6.5.3.1.

*See also:* [content hash](#content-hash), [three-prefix URL space](#three-prefix-url-space)

<a id="pure-functional-handler"></a>
### pure-functional handler

*(core)* A handler with an empty grant or none: it runs, but any impure operation (a tree lookup, a handler dispatch, a store) fails its capability check because nothing covers the target. — **Home:** core §6.2.
*Not to be confused with:* Not a statement about the handler's code style; it is a consequence of its grant.

*See also:* [serve bound](#serve-bound), [max_scope](#maxscope)

<a id="push"></a>
### push

*(EXTENSION-REVISION)* The convenience operation that sends local versions to a remote peer when the local head is ahead: it transfers the missing version entries, trie nodes and data entities, updates the remote-tracking pointer, and the remote integrates by fast-forward or merge. If the two heads have diverged it sends nothing and returns `diverged`. — **Home:** REVISION §4.4.9.
*Not to be confused with:* Not a version-transcription operation: push never writes the version's bindings into the recipient's live tree; that happens when the recipient merges or checks out.

*See also:* [pull](#pull), [remote-tracking pointer](#remote-tracking-pointer), [version-transcription operation](#version-transcription-operation), [merge](#merge)

<a id="put"></a>
### put

*Also:* system/tree:put

*(core)* The tree operation that binds a path to an entity's content hash, or, with no entity, removes the binding (the entity stays in the content store). — **Home:** core §6.3.
*Not to be confused with:* Not an overwrite of stored bytes: content is immutable; only the path binding changes.

*See also:* [tree](#tree), [removal](#removal), [content hash](#content-hash), [binding](#binding)

<a id="q-section"></a>
## Q

<a id="qualify-a-path"></a>
### qualify (a path)

*Also:* qualified

*(core)* To turn a peer-relative path into an absolute one by prefixing the local peer id. An already-absolute path passes through unchanged; it is never qualified twice. — **Home:** core §1.4.

*See also:* [peer-relative](#peer-relative), [path](#path), [canonicalize](#canonicalize)

<a id="query"></a>
### query

*Also:* system/history:query

*(EXTENSION-HISTORY)* The history handler's operation that returns a path's transitions, newest first, walking from its head pointer, with optional limit, since, before and event filters, and has_more when older ones remain. It needs the dual capability check with get on the path. — **Home:** HISTORY §4.3.1.
*Not to be confused with:* Not the query extension's index queries.

*See also:* [dual capability check](#dual-capability-check), [transition chain](#transition-chain), [rollback](#rollback)

<a id="query-expression"></a>
### query expression

*Also:* system/query/expression, type_filter, field_filters, ref_filter, path_filter, order_by

*(EXTENSION-QUERY)* The `system/query/expression` entity a caller sends to `find` or `count`: optional filters (`type_filter`, `field_filters`, `ref_filter`, `path_filter`, `path_prefix`) combined with AND, plus paging and ordering fields. `type_filter` is required when there are field filters. — **Home:** QUERY §4.1.

*See also:* [find](#lookup), [query operator](#query-operator), [empty_query](#emptyquery), [cursor](#cursor), [`path_prefix`](#pathprefix)

<a id="query-grant-constraints"></a>
### query grant constraints

*Also:* max_results, type_scope

*(EXTENSION-QUERY)* The constraint keys the query handler declares and reads from a query grant: `max_results` caps the results per query, and `type_scope` limits which entity types may be queried (required with content store scope). A grant carrying any other key is unreadable for this handler. — **Home:** QUERY §5.5.1. ***Definition owed.***

*See also:* [scope](#scope), [constraint](#constraint), [unreadable](#unreadable), [matching grant](#matching-grant)

<a id="query-operator"></a>
### query operator

*Also:* field predicate operator

*(EXTENSION-QUERY)* The comparison a field predicate applies. Level 1 requires `eq`, `not_eq`, `in` and `exists`; Level 2 adds `gt`, `lt`, `gte`, `lte`, `prefix`, `substring` and `contains`. Comparison rules depend on the field's type; an operator unsuited to the type, or a value of another type, is refused (400). — **Home:** QUERY §4.4.

*See also:* [query expression](#query-expression), [conformance level](#conformance-level)

<a id="quorum"></a>
### quorum

*Also:* group quorum, quorum constituent

*(EXTENSION-GROUP)* In the group extension: the signer set and threshold at the root of a group's identity, whose constituents are drawn from members, admins or founders by the group's governance rather than from one person's backup keys. Its K-of-N signatures authorize group decisions. — **Home:** GROUP §1.2.
*Not to be confused with:* Not a vote count for consensus among replicas: a signing set with its own identity records.

*See also:* [K-of-N node](#k-of-n-node), [governance](#governance), [quorum-update](#quorum-update), [quorum-publish](#quorum-publish), [attestation](#attestation), [identity](#identity)

<a id="quorum-publish"></a>
### quorum-publish

*(EXTENSION-QUORUM)* An attestation by a quorum about itself giving its current signers and threshold, optionally naming a handle. At a contact, a cached quorum-publish is the anchor a recovery of that handle is judged against. — **Home:** QUORUM §2.

*See also:* [contacts entry](#contacts-entry), [seed](#seed), [handle](#handle), [quorum-update](#quorum-update)

<a id="quorum-update"></a>
### quorum-update

*(EXTENSION-QUORUM)* An attestation by a quorum about itself that changes its signers or threshold, signed K-of-N by the set it replaces. Successive updates form one supersedes chain per quorum. — **Home:** QUORUM §2.

*See also:* [quorum](#quorum), [quorum-publish](#quorum-publish)

<a id="r-section"></a>
## R

<a id="racing-socket-tie-break"></a>
### racing-socket tie-break

*Also:* tie-break

*(EXTENSION-SIGNALING)* A local rule, such as a peer-id comparison, choosing which of two sockets to keep if a simultaneous open produces both. It is not a conformance surface. — **Home:** SIGNALING §7.4.1. ***Definition owed.***

*See also:* [simultaneous open](#simultaneous-open), [handshake role](#handshake-role)

<a id="rate-limiting"></a>
### rate limiting

*(EXTENSION-SIGNALING)* A deployment offering the unwrapped surface limits requests per source and per key and refuses excess with rate_limited rather than dropping it. On that surface it is the only admission there is; thresholds are deployment policy. — **Home:** SIGNALING §8.2.

*See also:* [admission](#admission), [unwrapped surface](#unwrapped-surface)

<a id="re-arm"></a>
### re-arm

*Also:* re-arms

*(EXTENSION-NETWORK)* To install a continuation's trigger again so it fires on the next event, as the reconnect backoff does after each failed retry. A continuation that re-arms itself by re-dispatch must be standing, because a one-shot deletes itself after the dispatch that re-installed it. — **Home:** NETWORK §4.1.1. ***Definition owed.***
*Not to be confused with:* Not the core's 'arm', which sets the standing capability a handler or continuation will exercise.

*See also:* [continuation](#continuation), [arm](#arm)

<a id="re-attenuation"></a>
### re-attenuation

*(EXTENSION-CONTINUATION)* For a cross-peer continuation: the installer narrows authority the target peer conferred on it into the `dispatch_capability`, so the chain roots at the target's authority and the installer is its leaf granter. It is ordinary capability attenuation, also when the root is role-derived. — **Home:** CONTINUATION §4.2.
*Not to be confused with:* Not role delegation: no role membership or re-derivable authority is passed on.

*See also:* [attenuation](#attenuation), [installer](#installer), [host peer](#host-peer), [three slots](#three-slots), [chain transport](#chain-transport)

<a id="re-derive-cascade"></a>
### re-derive cascade

*(EXTENSION-ROLE)* After a role definition changes, the handler re-issues role-derived capabilities for every current assignee of that role and revokes the old ones. — **Home:** ROLE §8.2.

*See also:* [cascade](#cascade)

<a id="re-encode"></a>
### re-encode

*Also:* re-encoding, fidelity act

*(CBOR)* To parse a received entity losslessly and encode it again canonically. Like relaying, it claims the result is still the sender's entity, so it must preserve every byte of meaning, including content the implementation does not model. — **Home:** CBOR §5.4.
*Not to be confused with:* Not a transform: deriving a new entity of your own gives a new content hash and is not a fidelity violation.

*See also:* [relaying an entity](#relaying-an-entity), [transform](#transform), [entity fidelity](#entity-fidelity), [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="re-encode-and-compare"></a>
### re-encode-and-compare

*(CBOR)* Validating a received value by re-encoding it to canonical form and comparing, never trusting a claimed hash without that check. — **Home:** core §1.11; CBOR §5.2.

*See also:* [re-encode](#re-encode)

<a id="re-installation"></a>
### re-installation

*Also:* re-install

*(EXTENSION-COMPUTE)* Calling install again for a root expression path that already has a subgraph. It is the one way to recover a frozen subgraph; if its audit fails, the previous metadata is left unchanged. — **Home:** COMPUTE §3.3.

*See also:* [install](#install), [frozen](#frozen), [subgraph](#subgraph)

<a id="reach-requirement"></a>
### reach requirement

*Also:* [MUST · reach]

*(core)* A requirement whose breach still leaves a peer working with peers that made the same choices, but unable to reach the rest. A conformant peer meets every correctness and security requirement; a floor-conformant peer also meets every reach requirement, marked `[MUST · reach]`. — **Home:** core §9.
*Not to be confused with:* Not a weaker MUST about network reachability: it is one of three kinds of requirement (correctness, security, reach), and breaking it does not make a peer non-conformant, only not floor-conformant.

*See also:* [floor](#floor), [conformance profile](#conformance-profile)

<a id="reach-back-serving"></a>
### reach-back serving

*Also:* dialer-side reentry

*(EXTENSION-SIGNALING)* The peer that dialed a connection must also dispatch inbound EXECUTE requests arriving on it, so the counterpart can wield the reciprocal grant. A peer serving only connections it accepted has built half of a symmetric establishment. — **Home:** SIGNALING §6.5.

*See also:* [reciprocal grant](#reciprocal-grant), [transport reentry contract](#transport-reentry-contract)

<a id="reachability-candidate"></a>
### reachability candidate

*(EXTENSION-NETWORK)* One address a peer might be reached at, typed host (a local address), srflx (its NAT mapping as another peer observed it) or relay (a public relay address), tried in that order. Candidates are session-scoped, travel only inside coordination messages, and are never published as transport profiles. — **Home:** NETWORK §6.7.3.
*Not to be confused with:* Close to an ICE candidate (RFC 8445), and not the core's signature candidate.

*See also:* [candidate](#candidate)

<a id="reachability-class"></a>
### reachability class

*Also:* reachability_class, full_duplex_listener, half_duplex_listener, held_connection_client, pollable_client, static_publisher

*(EXTENSION-NETWORK)* The category of a target that decides how the outbound dispatcher reaches it: full-duplex listener, half-duplex listener, held-connection client, pollable client, or static publisher. A static publisher is only ever fetched from, never dispatched to. — **Home:** NETWORK §10.

*See also:* [outbound dispatch](#outbound-dispatch), [most-live wins](#most-live-wins), [poll-fallback](#poll-fallback), [transport profile](#transport-profile)

<a id="reachability-facts"></a>
### reachability facts

*(EXTENSION-NETWORK)* The three things a peer cannot learn about itself without asking another peer: its observed address, whether it is publicly dialable (dial-back), and its typed candidate addresses. Gathering them is local; exchanging them is left to the punch protocol. Offering them is optional, but each rule is mandatory for a peer that offers them. — **Home:** NETWORK §6.7.

*See also:* [observe-address](#observe-address), [dial-back](#dial-back), [candidate](#candidate), [reflector](#reflector)

<a id="reactive-mode"></a>
### reactive mode

*Also:* reactive re-evaluation

*(EXTENSION-COMPUTE)* Automatic re-evaluation of an installed subgraph when a tree path it reads changes. Each re-evaluation runs under the installation grant with a fresh budget of its own, and writes its result only if the result's hash changed. — **Home:** COMPUTE §7.
*Not to be confused with:* Not reactive programming in a UI framework: it runs only on local tree writes, only for installed subgraphs, and never across the peer boundary.

*See also:* [install](#install), [installation grant](#installation-grant), [subgraph](#subgraph), [cascade](#cascade), [dependency](#dependency)

<a id="reactive-trigger"></a>
### reactive trigger

*Also:* reactive_trigger

*(EXTENSION-CONTINUATION)* An advance caused by the delivery of an event (a `deliver_to` arrival, an inbox route, a subscription notice), flagged by the deliverer. The deliverer needs no `advance` capability; the continuation advances under its own `dispatch_capability`. — **Home:** CONTINUATION §3.1b.
*Not to be confused with:* Not a reactive-programming stream: one delivery causes one advance.

*See also:* [administrative invoke](#administrative-invoke), [advance authority](#advance-authority), [trigger](#trigger), [standing continuation](#standing-continuation)

<a id="readable-grant"></a>
### readable (grant)

*Also:* grant_readable, readable scope

*(core)* A precondition on a grant entry, checked before any dimension is matched: it is a map whose required dimensions are present and well-formed, and whose scopes are maps with an array of text strings in `include`. — **Home:** core §3.6; core §5.2.
*Not to be confused with:* Not read permission on data.

*See also:* [grant](#grant), [scope](#scope), [capability](#capability)

<a id="reader"></a>
### reader

1. *(EXTENSION-IDENTITY)* The peer judging an identity statement from what it holds. Verdicts, anchors and confinement are stated per reader, and two readers holding different records can judge the same statement differently. — **Home:** IDENTITY §3.6. ***Definition owed.***

2. *(EXTENSION-IDENTITY)* A procedure that reads a statement's state, such as `process_attestation` or a walk that returns live certs; one run before a synced statement's signatures are kept sees it unsigned. — **Home:** IDENTITY §5.2. ***Definition owed.***

*See also:* [anchor](#anchor), [statement](#statement), [verdict](#verdict)

<a id="real-node"></a>
### real node

*Also:* is_real, stored node, nodes_equal

*(EXTENSION-REVISION)* *Retired in REVISION 4.0.* A term of the pairwise trie merge, which is gone. — **Home:** REVISION §5.5.

*See also:* [trie](#trie)

<a id="reap-rule"></a>
### reap rule

*Also:* grace_window, last_seen

*(EXTENSION-DISCOVERY)* When live discovery candidates are removed: at once on an mDNS goodbye or a carrier's own departure signal; otherwise when not seen again within a grace window (by default twice the last TTL). Backends with no departure signal never reap; their candidates go only on explicit unbinding or operator garbage collection. — **Home:** DISCOVERY §3.0.1.
*Not to be confused with:* Not wall-clock retention: a candidate is not kept for a fixed time.

*See also:* [watchable prefix](#watchable-prefix), [candidate](#candidate)

<a id="reason"></a>
### reason

*Also:* reason code, transport-error, keepalive-miss, auth-rejected, peer-shutdown, local-release, retry-exhausted, peer-idle

1. *(EXTENSION-NETWORK)* On system/peer/status: an optional kebab-case value saying why the status last changed, which selects the recovery (backoff-reconnect, re-handshake, preserve subscriptions, or terminal). An unrecognised value is treated as generic and falls back to backoff; an escalation keeps the reason that opened the failure episode. — **Home:** NETWORK §2.11.

2. *(EXTENSION-NETWORK)* On close and release requests: the reason code sent when a connection is closed gracefully (shutdown, idle, error, migration), which decides whether the remote keeps the subscriptions. — **Home:** NETWORK §9.1.

*See also:* [system/peer/status](#system-peer-status), [suspect](#suspect), [retry schedule](#retry-schedule)

<a id="reassembly"></a>
### reassembly

*Also:* reassemble_content

*(EXTENSION-CONTENT)* Rebuilding content by concatenating a blob's chunk payloads in list order. `reassemble_content` is a published algorithm only: code inside a handler may run it, but it must not be offered to outside callers as a function on the content store; they reach bytes through capability-checked operations. — **Home:** CONTENT §3.4.

*See also:* [substrate primitive](#substrate-primitive), [blob](#blob), [handler-centric access model](#handler-centric-access-model)

<a id="receive"></a>
### receive

*Also:* system/inbox:receive

*(EXTENSION-INBOX)* The inbox handler's single operation. It accepts an entity of any type, and the type says what it is: an async result, a subscription notification, a carried request, a raw deferred EXECUTE, or an application message. — **Home:** INBOX §3.1.

*See also:* [inbox](#inbox), [delivery](#delivery), [carried admission](#carried-admission), [write-ahead processing](#write-ahead-processing)

<a id="receive-boundary"></a>
### receive boundary

*(core)* The first checks an inbound frame meets: the whole-frame canonical check, the closed wrapper, the entity test, the width rule and every hash binding. A frame that fails them is refused with no `request`, because the responder cannot establish its name. — **Home:** core §4.11; core §6.5.

*See also:* [boundary](#boundary), [pre-admission refusal](#pre-admission-refusal), [request](#request), [included](#included), [resolution integrity](#resolution-integrity)

<a id="received-nesting-depth"></a>
### received nesting depth

*(core)* The bound on how deeply a received frame's structure may nest, enforced before any walk of it. — **Home:** core §6.5, §4.10(d). ***Definition owed.***

*See also:* [depth](#depth)

<a id="receiver"></a>
### receiver

*(EXTENSION-REGISTRY)* The peer that obtains a binding and decides whether to use it: it locates and verifies the issuer's signature, checks the binding's name against the name it asked for, and applies its own policy to the trust-anchor variant. Also called the consumer or the resolver. — **Home:** REGISTRY §3. ***Definition owed.***

*See also:* [trust anchor](#trust-anchor), [pin](#pin), [revocation](#revocation), [association check](#association-check), [receiver policy](#receiver-policy)

<a id="receiver-policy"></a>
### receiver policy

*(EXTENSION-REGISTRY)* Whether a binding is used is decided on the receiving side, by whether its trust-anchor variant passes the receiver's `accepted_trust_anchors`, whether its signature verifies against the expected authority, and whether it is pinned or revoked. Anyone may publish a binding claiming any name. — **Home:** REGISTRY §5, §1.
*Not to be confused with:* Not a registry-side admission check: the registry substrate gates no name claims.

*See also:* [receiver](#receiver)

<a id="reciprocal-grant"></a>
### reciprocal grant

*Also:* connection-scoped grant

*(EXTENSION-SIGNALING)* In a rendezvous-driven establishment, the capability the dialer mints for the acceptor so that either peer may originate requests. Its scope is what the dialer would grant this counterpart as an inbound dialer (default floor plus policy entry, advertisement-filtered), delivered after the handshake by content hash, held only for the live connection, and taking precedence over a durable held capability. — **Home:** SIGNALING §6.5.
*Not to be confused with:* Not generic back-direction authority on an asymmetric connection, and not the flat default floor.

*See also:* [minted-and-delivered ledger](#minted-and-delivered-ledger), [reach-back serving](#reach-back-serving), [advertisement-filtered](#advertisement-filtered), [establishment trigger](#establishment-trigger), [mint](#mint), [policy entry](#policy-entry)

<a id="reconcile"></a>
### reconcile

*Also:* intersect, prefer, reconcile strategies, union

*(EXTENSION-TYPE)* Merge diverged definitions of one logical type into one, by a named strategy — `intersect` (fields in all), `union` (all fields, the rest made optional) or `prefer` (the first wins) — and return the result for the caller to store. — **Home:** TYPE §7.6.

*See also:* [reconcile](#reconcile)

<a id="recoverysignal"></a>
### recovery_signal

*(EXTENSION-IDENTITY)* A controller event recorded when an identity operation left inconsistent state needing controller action, such as a cert bound at two paths after a failed move. It must not be pruned until cleared. — **Home:** IDENTITY §6.3.
*Not to be confused with:* Not a recovery of a compromised key (`identity-rotation-recovery`). 'Tombstone' here names this event, not a deletion marker.

*See also:* [controller-event](#controller-event), [publish_attestation](#publishattestation)

<a id="recursion-prevention"></a>
### recursion prevention

*Also:* self-guard

*(EXTENSION-HISTORY)* The history rule that the extension's own writes to the local peer's system/history/head paths are never recorded, so recording a transition cannot trigger another. Configuration writes under system/history/config are recorded normally, and other peers' history paths may be tracked. — **Home:** HISTORY §3.2.

*See also:* [head pointer](#head-pointer), [history-enabled path](#history-enabled-path)

<a id="redirect"></a>
### redirect

*Also:* system/subscription/redirect, alternatives

*(EXTENSION-SUBSCRIPTION)* The subscribe result (status 303, a `system/subscription/redirect`) a peer returns when it is at capacity for the prefix, optionally listing identities of current subscribers that may accept the subscription instead. Subscribers should follow at most 10 redirect hops. — **Home:** SUBSCRIPTION §2.6, §8.3.
*Not to be confused with:* Not an HTTP redirect of one request to the same resource: it points the subscriber at other peers that already receive the prefix.

*See also:* [bounded fan-out](#bounded-fan-out), [dissemination tree](#dissemination-tree)

<a id="reentrancy"></a>
### reentrancy

*Also:* reentrancy cascade, required excludes

*(EXTENSION-REVISION)* The feedback loop in which auto-versioning's own writes, or other engine state, under a tracked prefix would trigger further versions. A configuration with `auto_version` on whose prefix covers them must exclude `system/revision/*`, `system/tree/root/*`, `system/tree/tracking-config/*`, `system/history/*` and `system/clock/*`, and is rejected when written if it does not. — **Home:** REVISION §6.1.
*Not to be confused with:* Not re-entrant function calls, and not prevented by `exclude_types`: only path `exclude` breaks the loop.

*See also:* [pattern](#pattern), [prefix](#prefix), [tracked root](#tracked-root)

<a id="reference-algorithm-status"></a>
### REFERENCE (algorithm status)

*Also:* NORMATIVE, CONFORMANCE

*(core)* One of three labels on core algorithms: REFERENCE algorithms are illustrative, so the outcome must match but the steps may differ. NORMATIVE requires identical output; CONFORMANCE requires the same allow/deny result. — **Home:** core §7.
*Not to be confused with:* Not 'reference implementation'.

*See also:* [conformance](#conformance)

<a id="reference-evaluator"></a>
### reference evaluator

*(EXTENSION-COMPUTE)* The evaluation algorithm this document specifies. Implementing it is enough for conformance, and any alternate engine is judged by matching its materialized boundary. — **Home:** COMPUTE §11.
*Not to be confused with:* Not the core's REFERENCE algorithm status.

<a id="reference-field"></a>
### reference field

*(EXTENSION-COMPUTE)* A field of an expression that holds a system/hash naming another entity. In the expression grammar they are single values, except compute/apply.args and compute/let.bindings; a hash-like string in any other field is not a reference. — **Home:** COMPUTE §7.1.

<a id="reflection"></a>
### reflection

*Also:* STUN Binding

1. *(EXTENSION-SIGNALING)* The signaling service's second listener: a STUN Binding service over UDP, RFC 5389 unmodified and unauthenticated, telling a peer its observed public address. It is optional; any public STUN server can stand in. — **Home:** SIGNALING §9.3.
   *Not to be confused with:* Not runtime introspection.

2. *(EXTENSION-SIGNALING)* Observed-address reflection by the network extension's `observe-address` operation, which needs no service. The browser's STUN-derived candidates and this are never collapsed into each other. — **Home:** SIGNALING §9.3.

*See also:* [reflection_endpoints](#reflectionendpoints), [mapping](#mapping), [candidate](#candidate), [reflector](#reflector)

<a id="reflectionendpoints"></a>
### reflection_endpoints

*(EXTENSION-SIGNALING)* The advertise field in which a node lists its own STUN listeners as RFC 7064 stun: or stuns: URIs, never another node's. Absent and empty both mean it serves none; a consumer merges them into its reflector pool, deduplicated by exact bytes. — **Home:** SIGNALING §4.5.1.
*Not to be confused with:* Not a directory of third-party STUN servers.

*See also:* [advertise](#advertise), [reflection](#reflection)

<a id="reflector"></a>
### reflector

*Also:* reflector service

*(EXTENSION-NETWORK)* A peer that answers observe-address, telling the caller the source address it observed. One reflector's answer is advisory only; a peer compares several, and agreement indicates a stable mapping. — **Home:** NETWORK §6.7.1. ***Definition owed.***
*Not to be confused with:* Not a DDoS reflector, though a dial-back that accepted a body-supplied address would turn a peer into one.

*See also:* [observe-address](#observe-address), [observed address](#observed-address), [symmetric NAT](#symmetric-nat)

<a id="refless"></a>
### refless

*Also:* refless lookup

*(EXTENSION-TREE)* Of an entity or lookup: carrying no `refs:` block. A refless entity names another entity by its bare hash, and a reader finds it by looking up that hash, not by following a declared reference. — **Home:** TREE §3.3a. ***Definition owed.***

*See also:* [signature](#signature)

<a id="refusal"></a>
### refusal

*Also:* refuse, refused, refusal order

1. *(core)* A peer's coded answer declining a request or a frame before the handler acts on it. — **Home:** core §4.7; core §4.11. ***Definition owed.***
   *Not to be confused with:* Not every error: a refusal the handler's body makes once it runs is an outcome, not a refusal of admission.

2. *(core)* Rejecting a hash, key or peer id whose format code is unsupported, at the point where the receiver dispatches on or resolves the value, not wherever the value sits. — **Home:** core §1.2.

*See also:* [pre-admission refusal](#pre-admission-refusal), [outcome](#outcome), [error code](#error-code), [registry](#registry)

<a id="register-request"></a>
### register-request

*Also:* live registration, register-result

*(EXTENSION-REGISTRY)* The signed request, and the operation of the same name, by which a publisher asks a live registry to bind a name to its own peer id. It carries the name, the target peer id, transports, a requested ttl, a nonce and an issue time, and must carry the ownership proof; the answer is `200` with status `bound`, `202` with status `pending_review`, or an error. — **Home:** REGISTRY §6a.9.

*See also:* [ownership proof](#ownership-proof), [pending-binding](#pending-binding), [renew-request](#renew-request), [replay defense](#replay-defense)

<a id="registration"></a>
### registration

*Also:* register, unregister, registered handler

*(core)* Installing a handler through the `system/handler` handler's `register` operation, which stores the manifest at its pattern path, installs its types and creates its grant. `unregister` reverses it. — **Home:** core §6.1; core §6.13.

*See also:* [handler](#handler), [dispatch](#dispatch), [pattern](#pattern), [registration path](#registration-path), [registration capability](#registration-capability)

<a id="registration-capability"></a>
### registration capability

*(core)* The capability needed to register a handler; its `resources` scope on the handlers handler decides where handlers may be installed. — **Home:** core §6.2.

*See also:* [registration](#registration)

<a id="registration-path"></a>
### registration path

*(core)* The literal prefix at which the `system/handler` entity is bound and by which dispatch resolves it, as opposed to an advertised glob pattern. — **Home:** core §6.6.
*Not to be confused with:* Not the `pattern` field with a trailing `/*`; that is advertisement only.

*See also:* [registration](#registration)

<a id="registry"></a>
### registry

*Also:* registry substrate, static registry, live registry

1. *(EXTENSION-REGISTRY)* In the registry extension: a function from a human-shareable name to a peer identity and the means to reach it — peer id, bootstrap endpoints, attestations, trust anchor and ttl. Several backends can implement it at once, and the receiver's policy decides which answers it trusts. — **Home:** REGISTRY §1.
   *Not to be confused with:* Not a package or container registry, and not the core's code or type registries.

2. *(core)* The table of channel bindings; a binding exists only by its document and its row. — **Home:** core §4.0a.

*See also:* [content hash](#content-hash), [channel binding](#channel-binding), [reserved](#reserved), [type](#type), [code registry](#code-registry), [type registry](#type-registry), [peer-issued](#peer-issued), [resolve / resolution](#resolve-resolution), [resolver-config](#resolver-config), [receiver](#receiver)

<a id="registry-peer"></a>
### registry peer

*(EXTENSION-REGISTRY)* An ordinary peer whose tree holds `system/registry/binding` entities it publishes, with no special infrastructure role. It runs either curated (signs by operator tooling, no live protocol) or live (runs the `register-request` handler). — **Home:** REGISTRY §1, §6a.1, §6a.9.
*Not to be confused with:* Not a central server: a registry peer is just a peer, and its bindings are ordinary entities in its tree.

*See also:* [registry](#registry)

<a id="registry-issue-binding"></a>
### registry-issue-binding

*Also:* system/capability/registry-issue-binding, registry-revoke-binding

*(EXTENSION-REGISTRY)* A registry's own act of signing a binding with its key and publishing it under its by-name pointer, and the capability that gates that act. The same capability gates approving and denying queued requests; requesters reach it only through `register-request`, which has its own capability. — **Home:** REGISTRY §6a.8, §6a.9.1, §6a.9.3.

*See also:* [registry](#registry), [register-request](#register-request), [pending-binding](#pending-binding), [operator](#operator)

<a id="rejected-marker-kind"></a>
### rejected (marker kind)

*(EXTENSION-CONTINUATION)* The kind of chain-error marker bound by the receiving peer's dispatcher when an inbound chain dispatch is refused on its capability check before reaching any handler. Only requests carrying a chain id produce one. — **Home:** CONTINUATION §3.10.

*See also:* [chain-error marker](#chain-error-marker), [mirror-pointer pattern](#mirror-pointer-pattern), [component-owned authority](#component-owned-authority)

<a id="relative-path"></a>
### relative path

*Also:* relative: true

*(EXTENSION-COMPUTE)* A path in a compute lookup marked `relative: true`. It is resolved against the subgraph root, so the same expression works wherever the subgraph is installed. — **Home:** COMPUTE §2.1.
*Not to be confused with:* Not a peer-relative path: a peer-relative path is read under the local peer's namespace, a relative path under the subgraph root.

*See also:* [peer-relative](#peer-relative), [root](#root), [portable](#portable), [subgraph](#subgraph)

<a id="relay-envelope"></a>
### relay envelope

*Also:* outer request, outer envelope

*(EXTENSION-RELAY)* The outer request a relay decodes: a `forward-request` (Mode F) or `store-entry` (Mode S), whose fields (`destination`, `next_hop`, `namespace`, `ttl_hops`) are all routing uses. It carries the inner envelope by hash, and the relay must hold that inner envelope as opaque bytes. — **Home:** RELAY §9.

*See also:* [inner envelope](#inner-envelope), [next hop](#next-hop), [store-entry](#store-entry), [envelope opacity](#envelope-opacity)

<a id="relay-mode"></a>
### relay mode

*Also:* Mode F, Mode S, Mode A, Mode C

*(EXTENSION-RELAY)* One of four ways the `system/relay` handler carries envelopes: Mode F (forward toward the destination), Mode S (store-and-poll: the sender puts, the receiver polls), Mode A (aggregate many publishers) and Mode C (circuit between two peers that cannot dial each other). Only F and S are specified; A and C are named, not specified. — **Home:** RELAY §1.

*See also:* [named for forward-compatibility](#named-for-forward-compatibility), [store-entry](#store-entry), [forwarding plane](#forwarding-plane), [Mode S fallback](#mode-s-fallback)

<a id="relay-peer"></a>
### relay peer

*Also:* relay, relayed, relaying

*(EXTENSION-RELAY)* A peer running the relay extension's `system/relay` handler, which forwards requests to other peers. The caller targets the relay handler's path, not the remote peer's URI. — **Home:** RELAY §1; core §1.4.
*Not to be confused with:* Not a privileged infrastructure node; it adds no authority, and the origin's capability chain passes through unchanged.

<a id="relay-side-capability"></a>
### relay-side capability

*Also:* relay-forward, relay-put, relay-poll, relay-advertise

*(EXTENSION-RELAY)* An ordinary capability a relay enforces for the right to use it: `relay-forward`, `relay-put`, `relay-poll` or `relay-advertise`, one per operation. It is separate from the authority the inner request carries, which the relay never checks or extends. — **Home:** RELAY §5.2.
*Not to be confused with:* Not part of the originator's capability chain: the relay constructs no link in it.

*See also:* [self-poll default grant](#self-poll-default-grant), [Mode S fallback](#mode-s-fallback), [forwarder](#forwarder)

<a id="relaying-an-entity"></a>
### relaying an entity

*(CBOR)* Storing the original and forwarding the original. It claims the entity is still the sender's, so every byte of meaning, including unknown content, must be kept. — **Home:** CBOR §5.4.
*Not to be confused with:* Not a transform, which produces a new entity and hash.

<a id="release-peer"></a>
### release-peer

*(EXTENSION-NETWORK)* The network operation that ends a maintained peer relationship: it stops keepalive, removes the lifecycle continuations and subscriptions, and on shutdown discards pending deliveries and closes the connection. It is the only exit from retry-forever reconnection. — **Home:** NETWORK §4.2.

*See also:* [network handler](#network-handler), [retry schedule](#retry-schedule), [pending delivery](#pending-delivery)

<a id="remainingexecutions"></a>
### remaining_executions

*(EXTENSION-CONTINUATION)* A continuation's count of executions left: null means unlimited (standing); otherwise it is decremented when a dispatch is accepted, not when it completes, and 0 means exhausted. — **Home:** CONTINUATION §2.1.

*See also:* [standing continuation](#standing-continuation), [exhaustion](#exhaustion), [completed forward dispatch](#completed-forward-dispatch)

<a id="remedy"></a>
### remedy

*(core)* What the caller must do to fix a refused request. The core uses it to decide error codes: two conditions with different remedies get different codes, and one remedy gets one code. — **Home:** core §4.7; core §3.3. ***Definition owed.***

*See also:* [error code](#error-code), [refusal](#refusal)

<a id="remote-denial-of-service"></a>
### remote denial of service

*(core)* The classification given to a store or index boundary that crashes or invokes undefined behaviour on input a caller can control; such a boundary must fail closed instead. — **Home:** core §5.4.
*Not to be confused with:* Not only flooding: a single malformed path that crashes the peer counts.

*See also:* [resilience](#resilience), [resource bounds](#resource-bounds)

<a id="remote-tracking-pointer"></a>
### remote-tracking pointer

*Also:* remote head

*(EXTENSION-REVISION)* A per-prefix binding at `system/revision/{H}/remotes/{peer_id}` holding the hash of the last version this peer knows the remote peer has. Push updates it, `status` reports it, and it keeps versions it points to from being garbage collected; it stays local to the peer. — **Home:** REVISION §3.1. ***Definition owed.***

*See also:* [push](#push), [status](#status), [prefix](#prefix)

<a id="removal"></a>
### removal

*Also:* remove

1. *(core)* Of a path binding: a `put` with no entity removes the binding at the path; the entity stays in the content store. — **Home:** core §6.3.
   *Not to be confused with:* Not deletion of content: content is addressed by hash and may be bound elsewhere.

2. *(core)* Of a policy entry: deleting it restores fallback to the `default` entry, which is different from writing it with empty grants (that suppresses fallback). — **Home:** core §6.2.

*See also:* [put](#put), [policy entry](#policy-entry), [revoke](#revoke)

<a id="removemember"></a>
### remove_member

*(EXTENSION-GROUP)* The group handler operation that removes a member: it deletes the member entry and the member's role assignments in the group's context, removes memberships that cascade from it, and, if the member was a quorum constituent, chains into a quorum-update under the ordered-writes rules. — **Home:** GROUP §6.3.
*Not to be confused with:* Not a revocation: it deletes records and writes no revocation marker, so capabilities issued to the member stay valid.

*See also:* [member](#member), [cascading membership](#cascading-membership), [chained quorum-update ordered writes](#chained-quorum-update-ordered-writes), [revoke](#revoke)

<a id="rendezvous"></a>
### rendezvous

*(EXTENSION-SIGNALING)* Two peers meeting by both reaching the same rendezvous key at the same provider within the bucket's lifetime. Meeting introduces them; it never authorizes the session. — **Home:** SIGNALING §1.2.
*Not to be confused with:* Not rendezvous hashing (highest-random-weight), which picks the provider.

*See also:* [rendezvous key](#rendezvous-key), [rendezvous mailbox](#rendezvous-mailbox), [bucket](#bucket), [carrier](#carrier), [rendezvous hash](#rendezvous-hash)

<a id="rendezvous-backend"></a>
### rendezvous backend

*(EXTENSION-DISCOVERY)* The discovery backend that meets counterparts at a keyed mailbox on a signaling peer. Only the tag, secret and lobby key modes discover; pair mode does not. A rendezvous candidate never carries an identity hint, so trust on first use is its ceiling; its endpoint hint identifies the specific deposit; and a secret-mode candidate must not carry the secret or the derived key. — **Home:** DISCOVERY §5.5.
*Not to be confused with:* A key is a meeting point, not a peer: naming the key would hand the name to whoever stands there next.

*See also:* [carrier](#carrier), [identity_hint](#identityhint), [trust](#trust)

<a id="rendezvous-hash"></a>
### rendezvous hash

*Also:* rendezvous-hash, highest-random-weight, HRW

*(EXTENSION-REGISTRY)* The rule by which two peers independently pick the same signaling server from a pool: each member's weight is SHA-256 of the 33-byte rendezvous key followed by the UTF-8 bytes of the endpoint string exactly as published, and the highest weight wins, ties to the lower endpoint. It runs within the lowest priority tier present. — **Home:** REGISTRY §3b.3.
*Not to be confused with:* Not just any highest-random-weight hash: operand order, digest, member identity and comparison are all fixed, because two different choices split every pair.

*See also:* [service advertisement](#service-advertisement), [priority](#priority), [rendezvous key](#rendezvous-key)

<a id="rendezvous-key"></a>
### rendezvous key

*Also:* rendezvous_key, system/signaling/rendezvous-key

*(EXTENSION-SIGNALING)* The value both peers derive independently from a mode and an agreed input: a content hash over a domain-tagged, separator-joined payload, its digest format pinned to the SHA-256 floor whatever the deriving peer's home format, so it is exactly 33 bytes. The service compares it byte-wise and learns nothing else. — **Home:** SIGNALING §3.1.
*Not to be confused with:* Not a secret key: outside secret mode it is public, a mailbox address.

*See also:* [rendezvous](#rendezvous), [rendezvous hash](#rendezvous-hash), [bucket](#bucket)

<a id="rendezvous-mailbox"></a>
### rendezvous mailbox

*(EXTENSION-SIGNALING)* The signaling service itself, which holds an opaque blob at an opaque key for a few seconds and never decodes it. — **Home:** SIGNALING §1.

*See also:* [rendezvous](#rendezvous), [rendezvous key](#rendezvous-key), [bucket](#bucket)

<a id="renew"></a>
### renew

*Also:* `system/protocol/connect:renew`, connect:renew, renewal

1. *(core)* A connect operation, on an established session only, that returns what the `authenticate` exchange would deliver at that moment. It counts against the handshake rate bound. — **Home:** core §4.4.

2. *(EXTENSION-SUBSCRIPTION)* Of a subscription: a new subscribe with the same subscriber, pattern and deliver_uri but a fresh deliver token; the server replaces the stored token and keeps the subscription id. — **Home:** SUBSCRIPTION §5.3.
   *Not to be confused with:* Not the connect operation that renews a session.

3. *(core)* On an established session, the session's own operation that returns what `authenticate` would deliver now, minted from current policy. Renewal never implies revocation. — **Home:** core §4.4.
   *Not to be confused with:* Not an extension of an existing token's expiry.

*See also:* [connect operation](#connect-operation), [authenticate](#authenticate), [policy entry](#policy-entry), [revoke](#revoke), [session](#session), [subscription](#subscription)

<a id="renew-request"></a>
### renew-request

*(EXTENSION-REGISTRY)* The signed request by which the holder of a peer-issued binding's target extends its lifetime: the registry issues a successor that supersedes it. It needs the same ownership proof as registration and carries a nonce and issue time, because a replayed renew would keep a binding alive past its intended lapse. — **Home:** REGISTRY §6a.9.

*See also:* [register-request](#register-request), [replay defense](#replay-defense), [supersedes chain](#supersedes-chain), [ttl](#ttl)

<a id="replay"></a>
### replay

*Also:* replay window, replayed

1. *(core)* Of a request: presenting it again while it is unexpired. A request not proven fresh can be presented again only at its `audience` until its `expires_at`; idempotent handlers and `once` reduce the window. — **Home:** core §1.4; core §4.2a.
   *Not to be confused with:* Not prevented by the core in general: the core keeps no record of requests.

2. *(core)* Of channel bytes: re-sending recorded bytes on a session. Over a secure binding, a session's bytes arrive without replay. — **Home:** core §1.12; core §4.0.

*See also:* [once](#once), [presented](#presented), [channel binding](#channel-binding), [expires_at](#expiresat)

<a id="replay-defense"></a>
### replay defense

*Also:* replay-defended

*(EXTENSION-REGISTRY)* A signed registry request carries a nonce and an issue time, and the registry rejects a nonce it has already seen from that requester within the issue-time window. A request carries this defense exactly when replaying it would change state again: registration and renewal do, revocation does not. — **Home:** REGISTRY §6a.9.2.
*Not to be confused with:* Not authorization: it stops a captured request being re-run, while an unsigned fresh one is stopped only by the ownership proof.

*See also:* [replay](#replay), [ownership proof](#ownership-proof), [register-request](#register-request), [renew-request](#renew-request)

<a id="request"></a>
### request

*Also:* EXECUTE

1. *(core)* An EXECUTE with everything sent alongside it: a request is its envelope, the root and everything in `included`. — **Home:** core §3.3.
   *Not to be confused with:* Not only the EXECUTE root entity: the root's hash does not cover `included`.

2. *(core)* `request` (response field): the name of the envelope a response answers — SHA-256 over the root's content hash and every `included` key in order. A caller accepts a response only by it. — **Home:** core §3.3; CBOR §5.3.

*See also:* [envelope](#envelope), [included](#included), [resend](#resend), [`request_id`](#requestid), [request's view](#request-s-view)

<a id="request-s-view"></a>
### request's view

*Also:* ctx

*(core)* The store plus what one request's `included` carries, used to resolve hashes during that request's dispatch only. — **Home:** core §5.1; core §6.5.

*See also:* [request](#request), [included](#included), [resolve / resolution](#resolve-resolution)

<a id="requestid"></a>
### `request_id`

*(core)* An author-chosen, signed identifier on an EXECUTE, unique among its own live requests; a response carries it so the caller can route it. — **Home:** core §3.2; core §6.11.
*Not to be confused with:* Not proof of which request a response answers; that is `request`.

*See also:* [request](#request)

<a id="required-floor"></a>
### required floor

*(EXTENSION-NETWORK)* The liveness slice, the least a peer must build to be network-conformant — status writes on connection changes plus the keepalive loop. — **Home:** NETWORK §12.1.1.

*See also:* [floor](#floor)

<a id="requirement-kinds"></a>
### requirement kinds

*Also:* correctness, security

*(core)* Every core requirement is one of three kinds: correctness (breaking it gives wrong answers), security (breaking it lets an unauthorized party act), or reach (breaking it still works with like-minded peers but not the rest). Conformant peers meet the first two; floor-conformant peers also meet reach. — **Home:** core §9.

*See also:* [conformance](#conformance), [floor](#floor)

<a id="resend"></a>
### resend

*(core)* Sending a request again, after any answer or none. A resend is a new request with a new `request_id`, unless the request carries `once`, which keeps its `request_id` and `expires_at`. — **Home:** core §4.2a.
*Not to be confused with:* Not a transport retry of the same bytes.

*See also:* [request](#request), [once](#once), [replay](#replay)

<a id="reserved"></a>
### reserved

1. *(core)* Of a code in a code table: held, not allocated. A peer must not emit a reserved code and must refuse one it receives in an address with the table's unsupported code. — **Home:** core §1.2.

2. *(core)* The status a code table gives each code: Production (every peer supports it; it is the floor), Validated (allocated, with cross-implementation byte equality established; a peer may support it), Allocated with validation deferred (the algorithm is final, cross-implementation agreement is not yet established), or Reserved (held, not allocated). — **Home:** core §1.2.

3. *(core)* Paths beginning `./` or `../` are reserved for future directory-relative meaning and must be rejected. — **Home:** core §1.4.

*See also:* [reserved name](#reserved-name), [reserved context name](#reserved-context-name), [address](#address)

<a id="reserved-context-name"></a>
### reserved context name

*(EXTENSION-ROLE)* One of the context names `admin`, `public`, `group`, `service`, `social` and `trust`, which the role extension lists as reserved. No rule states what the reservation requires. — **Home:** ROLE header (Owned namespaces). ***Definition owed.***

*See also:* [reserved name](#reserved-name)

<a id="reserved-name"></a>
### reserved name

*Also:* reserved role names, reserved_role_name

*(EXTENSION-ROLE)* A role name the `:define` operation refuses with `400 reserved_role_name`: `assignment`, `excluded` and `derived-tokens`, because those are the names of subtrees in every context. — **Home:** ROLE §3.2.

*See also:* [context](#context), [role](#role), [convention](#convention), [reserved context name](#reserved-context-name)

<a id="reserved-words-serving-mode-demux"></a>
### reserved words (serving-mode demux)

*Also:* reserved-word table

*(EXTENSION-NETWORK)* The literal first path segments content, manifest and peers that a co-located serving listener checks before trying to parse a peer id. Other specifications may register more, but each must be shorter than the shortest encoded peer id so it can never parse as one. — **Home:** NETWORK §6.5.6.

*See also:* [route demux](#route-demux), [serving mode](#serving-mode), [reserved](#reserved)

<a id="resilience"></a>
### resilience

*(core)* Staying up under the load a peer admits; the core makes it a normative property, not an optimization. — **Home:** core §4.9.

*See also:* [resource bounds](#resource-bounds), [remote denial of service](#remote-denial-of-service)

<a id="resolution"></a>
### resolution

*(EXTENSION-REVISION)* A write to a path in a version whose base state shows that path as an open conflict. It is read from the history and needs no field. A person's resolution and a configuration's are not told apart, so a peer's [own resolution](#own-resolution) never answers one. — **Home:** REVISION §3.5, §5.1.
*Not to be confused with:* Not path resolution (core §5.4), name resolution (REGISTRY) or `deletion_resolution`.

<a id="resolution-integrity"></a>
### resolution integrity

*(core)* The rule that an entity used for any authority decision must never be reached through an address not verified against its content. It is met by binding every `included` key to its entity at the receive boundary. — **Home:** core §1.8.

*See also:* [included](#included), [receive boundary](#receive-boundary), [content hash](#content-hash)

<a id="resolution-log"></a>
### resolution-log

*Also:* resolution logging

*(EXTENSION-REGISTRY)* An optional record a peer writes for each top-level name resolution, at `system/registry/resolution-log/{seq}`: the name, which backend answered, the status, a reason distinguishing a miss from a rejected find, and whether it came from the transport-fallback loop. Entries are kept in a ring buffer with a per-peer sequence that survives restarts. — **Home:** REGISTRY §11.2.

*See also:* [resolve / resolution](#resolve-resolution), [transport-fallback loop](#transport-fallback-loop)

<a id="resolve"></a>
### resolve

*Also:* resolution, resolved, system/registry:resolve

1. *(core)* Resolving a hash to an entity: looking it up through the request's view (`ctx`). A failed resolution is a refusal, never a fallback. — **Home:** core §5.1; core §6.5.

2. *(EXTENSION-REGISTRY)* In the registry extension: turning a user-facing name into a peer id and transports by consulting the backends of the resolver chain in priority order and returning the first result that passes validation. The result's status is `resolved`, `not_found` (one backend's miss) or `chain_exhausted` (no backend gave a validated hit). — **Home:** REGISTRY §1, §2.1, §2.2, §6a.4.
   *Not to be confused with:* Not the core's resolution of a hash to an entity.

3. *(EXTENSION-REVISION)* Of a revision conflict: the `resolve` operation, which binds an entity the [conflict unit](#conflict-unit) shows (or nothing) at the path and unbinds the record and the unit's kept copies, never an edited copy. It does not create a version; the next version records the accept. — **Home:** REVISION §4.4.5.
   *Not to be confused with:* Not the core sense of resolving a hash to an entity through the request's view.

*See also:* [dispatch](#dispatch), [request](#request), [policy entry](#policy-entry), [resolution integrity](#resolution-integrity), [type](#type), [handler resolution](#handler-resolution), [type resolution](#type-resolution), [registry](#registry), [resolver-config](#resolver-config), [receiver](#receiver)

<a id="resolve-resolution"></a>
### resolve / resolution

*(core)* Picking the policy entry for a caller — exact hex match, then exact Base58 peer-id match, then `default`. — **Home:** core §6.2.

*See also:* [resolve / resolution](#resolve-resolution)

<a id="resolvecontrollerforgrants"></a>
### resolve_controller_for_grants

*(EXTENSION-IDENTITY)* The rule that picks the top-level controller cert a peer's `controller_grants` apply to: a live, verifying controller cert issued by the trusted quorum and not ended; among several, the one with the lowest content hash. Sub-controllers do not inherit those grants. — **Home:** IDENTITY §3.2.

*See also:* [concurrent multi-controller](#concurrent-multi-controller), [trusts_quorum](#trustsquorum), [identity-resolved](#identity-resolved)

<a id="resolvenexthop"></a>
### resolve_next_hop

*Also:* computed routing

*(EXTENSION-ROUTE)* A named hook through which a future computed-routing extension (a live DHT lookup, link-state) could choose a next hop by function rather than from the stored route table. It is named, not specified. — **Home:** ROUTE §4.

*See also:* [route table](#route-table), [next hop](#next-hop), [named for forward-compatibility](#named-for-forward-compatibility)

<a id="resolver-ceiling"></a>
### resolver ceiling

*Also:* hints.max_ttl, local maximum, resolver side

1. *(EXTENSION-REGISTRY)* A maximum a resolver may set, per resolver-chain entry at `hints.max_ttl`, on how long it honours that backend's bindings: the effective lifetime is the lesser of the binding's ttl and the ceiling, computed at resolution and never written back. A binding with no ttl takes the ceiling; a ceiling of 0 counts as undeclared. — **Home:** REGISTRY §6a.9.2.
   *Not to be confused with:* Not the issuer's `max_ttl`, which bounds what a registry issues. Not a re-issue: the binding's bytes and hash are unchanged.

2. *(EXTENSION-REGISTRY)* An optional per-chain-entry ceiling at `hints.max_ttl` on how long the resolver honours that backend's bindings. The effective lifetime is the smaller of the binding's ttl and the ceiling, computed at resolution and never written back; 0 means no ceiling, and a binding with no ttl gets the ceiling. — **Home:** REGISTRY §6a.9.2.
   *Not to be confused with:* Not a re-issue: the binding's bytes and hash are unchanged.

*See also:* [ttl](#ttl), [resolver-config](#resolver-config), [store-first rule](#store-first-rule), [pin](#pin)

<a id="resolver-config"></a>
### resolver-config

*Also:* resolver chain, resolver_chain, resolver-chain entry, set-resolver-config, get-resolver-config

*(EXTENSION-REGISTRY)* A peer's own configuration of name resolution, never synced: the resolver chain (an ordered list of backends, each with a priority, accepted trust anchors and hints), the pinned bindings, and the name-shape rules that decide which backends may see a name. It is written through `set-resolver-config`, or seeded out-of-band. — **Home:** REGISTRY §4, §4.3.

*See also:* [priority](#priority), [pin](#pin), [name-transmitting backend](#name-transmitting-backend), [resolver ceiling](#resolver-ceiling), [store-first rule](#store-first-rule), [swap discipline](#swap-discipline)

<a id="resolver-handler-contract"></a>
### resolver-handler contract

*(EXTENSION-REGISTRY)* What every backend implements so the resolver can use it: the `resolve` operation returning the fixed resolution-result shape, and `invalidate-cache`. Resolve is also invoked when a cached transport fails, not only on first contact. — **Home:** REGISTRY §2.

*See also:* [backend](#backend), [meta-resolver](#meta-resolver), [fallback re-resolve](#fallback-re-resolve)

<a id="resource"></a>
### resource

*Also:* resource target, resource-target

*(core)* `resource` (EXECUTE field): the authorization target of a request — the data paths it accesses, as a resource target with `targets` and `exclude`. It is separate from the URI, which routes to the handler. — **Home:** core §6.4; core §3.2.
*Not to be confused with:* Not a REST resource identified by the URI; URI and resource may differ.

*See also:* [grant](#grant), [URI](#uri), [dispatch](#dispatch), [resilience](#resilience), [`resources`](#resources), [resource admission](#resource-admission), [resource bounds](#resource-bounds)

<a id="resource-admission"></a>
### resource admission

*(core)* The dispatch step that refuses a request whose resource paths are invalid (`400 invalid_path`), before handler resolution and before scope. — **Home:** core §5.2.

*See also:* [resource](#resource)

<a id="resource-bounds"></a>
### resource bounds

*(core)* Finite limits a peer must have and enforce on what it admits (payload size, chain depth, unauthenticated sessions and more); the values are left to the deployment. — **Home:** core §4.10.

*See also:* [resource](#resource)

<a id="resource-limit"></a>
### resource-limit

*Also:* evaluation-limit

1. *(EXTENSION-COMPUTE)* Of a private guard: an implementation's own extra bound (scan depth, wall-clock) that trips outside the protocol, as a transport or resource failure, and never as a budget_exhausted value. — **Home:** COMPUTE §4.2.

2. *(EXTENSION-COMPUTE)* Of a compute/error: one of budget_exhausted, depth_exceeded or cascade_limit, returned as a value, which every engine must raise at the same logical point. — **Home:** COMPUTE §11.1. ***Definition owed.***

*See also:* [observable operation budget](#observable-operation-budget), [materialized boundary](#materialized-boundary)

<a id="resources"></a>
### `resources`

*Also:* grant dimension

*(core)* The data-path scope of a grant entry — which paths may be accessed, with optional excludes. — **Home:** core §5.4; core §3.6.

*See also:* [resource](#resource)

<a id="responder"></a>
### responder

*Also:* peer that answers

*(core)* The peer that answers: on a session, the session's peer; for a response forwarded or delivered by `deliver_to`, the request's `audience`. In connection setup it is the side that accepts the channel and sends the first frame. — **Home:** core §3.3; core §4.1.
*Not to be confused with:* Not a server in a client/server split: either peer may be responder for a given response.

*See also:* [initiator / responder](#initiator-responder), [audience](#audience)

<a id="restatement"></a>
### restatement

*(core)* A short-form copy of a rule whose normative home is another section, such as a conformance-floor row. It carries the same meaning as its home and names that home; where the two differ, the home governs. — **Home:** core §9.1.
*Not to be confused with:* Not a second definition: a restatement adds no rule of its own.

*See also:* [normative home](#normative-home), [row](#row)

<a id="restriction-bearing"></a>
### restriction-bearing

*Also:* restriction-bearing container

*(core)* Said of a container in which every key restricts what is allowed: a grant's `constraints` and a capability's `delegation_caveats`. A key in it that the reader does not understand denies, instead of being ignored. — **Home:** core §2.10.
*Not to be confused with:* Not ordinary open-type data: elsewhere an unknown field is ignored (MUST-ignore); here it fails closed.

*See also:* [open type](#open-type), [delegation caveats](#delegation-caveats), [fail-closed](#fail-closed), [MUST-ignore](#must-ignore)

<a id="result-path"></a>
### result path

*Also:* result_path

*(EXTENSION-COMPUTE)* The tree path where reactive re-evaluation writes a subgraph's result, fixed at install and recorded on the subgraph metadata. It defaults to the root expression path plus `/result`, and the installation grant must cover writing to it. — **Home:** COMPUTE §7.2.

*See also:* [subgraph](#subgraph), [install](#install), [materialized](#materialized)

<a id="resume"></a>
### resume

*Also:* system/continuation:resume, resumer

*(EXTENSION-CONTINUATION)* The continuation handler's operation that rebuilds the request saved in a suspended continuation, deletes the suspended entity, and dispatches the request under the capability the resumer presented, as a fresh root. — **Home:** CONTINUATION §3.7.
*Not to be confused with:* Not resumption under the original authority: the resumer's own capability must cover the reconstructed target.

*See also:* [suspended continuation](#suspended-continuation), [abandon](#abandon), [fresh root](#fresh-root)

<a id="retention"></a>
### retention

*Also:* retain, release_retention

1. *(EXTENSION-COMPUTE)* Of the links of an installation grant's chain: kept, with each link's signature, for as long as an installed subgraph relies on that chain. The authority ends when the subgraph's binding ends, and a link is released only when nothing else still relies on it. — **Home:** COMPUTE §3.3.

2. *(EXTENSION-COMPUTE)* Of content-store entities: kept reachable by garbage collection because an installed subgraph, or a live closure, continuation or pending reactive evaluation, refers to them by hash. Resuming with a binding missing yields scope_unreachable, never a silent substitute. — **Home:** COMPUTE §3.3.

3. *(EXTENSION-IDENTITY)* Holding a statement or capability, unbound, while its signatures are kept; the binding that makes it reachable ends the retention. The order is retain, keep, bind, release. — **Home:** IDENTITY §6.2.

4. *(EXTENSION-IDENTITY)* How long controller events are kept before pruning: implementation-defined for failure observations; a recovery signal must not be pruned until cleared. — **Home:** IDENTITY §6.3.

*See also:* [held](#held), [stored authority](#stored-authority), [installation grant](#installation-grant), [keep](#keep), [scope](#scope), [recovery_signal](#recoverysignal)

<a id="retention-ceiling"></a>
### retention ceiling

*Also:* max_retention_ms, relay_store_retention

*(EXTENSION-RELAY)* The longest a Mode S relay will keep a stored entry, configured as `relay_store_retention` and published as `limits.max_retention_ms`. An entry that asks for longer, or for no expiry, is accepted with its expiry clamped to the ceiling, not refused. — **Home:** RELAY §8.1.

*See also:* [max_storage_bytes](#maxstoragebytes), [expires_at](#expiresat)

<a id="retention-contract-content"></a>
### retention contract (content)

*(EXTENSION-CONTENT)* Blobs and chunks persist in the content store when the entity referring to them is revised: a revision must not remove the old blob as a side effect. There is no protocol operation to delete content entities; removal is local garbage collection or an administrative tool. — **Home:** CONTENT §6.6.

*See also:* [blob](#blob), [chunk](#chunk), [content store](#content-store)

<a id="retry"></a>
### retry

*(channel)* In the ecs exchange, the responder's answer that names another suite from the initiator's offer instead of the first; the initiator then sends a fresh first handshake message under that suite. — **Home:** ECS §2. ***Definition owed.***

*See also:* [suite](#suite), [channel binding](#channel-binding)

<a id="retry-schedule"></a>
### retry schedule

*Also:* backoff, failing_since, next_attempt_at

*(EXTENSION-NETWORK)* The reconnect delays for a failing peer, computed as a pure function of failing_since and the backoff configuration; attempt and next_attempt_at are derived, never stored. By default retries never stop; the optional max_attempts and max_elapsed_ms bounds end them with reason retry-exhausted. — **Home:** NETWORK §2.2.1.

*See also:* [reason](#reason), [release-peer](#release-peer), [transition-written](#transition-written)

<a id="reverse-canonicalization"></a>
### reverse canonicalization

*(core)* An operation that does not exist. Nothing removes a peer ID prefix from a path; canonicalization only turns peer-relative paths into absolute ones. — **Home:** core §5.4.

<a id="reverse-hash-index"></a>
### reverse hash index

*Also:* ref_filter

*(EXTENSION-QUERY)* An index from a content hash to the entities whose data references it, at any nesting depth, recording each referrer's path, type and top-level field. An empty answer means nothing references the hash, so it is safe to collect. — **Home:** QUERY §2.2.
*Not to be confused with:* Not the core's reverse index (hash to the path where it is bound): this maps a hash to the entities that point at it.

*See also:* [hash reference](#hash-reference), [cascade](#cascade), [secondary index](#secondary-index), [reverse index](#reverse-index)

<a id="reverse-index"></a>
### reverse index

*Also:* reverse canonicalization, reverse index; reverse canonicalization

*(core)* A map from content hash to the path where a peer bound that entity, which the peer builds by recording bindings as it makes them. It is how revocation markers and stored capabilities are found without knowing another extension's path scheme. — **Home:** core §3.5.

<a id="revert"></a>
### revert

*Also:* inverse diff

*(EXTENSION-REVISION)* The convenience operation that undoes one version's changes, applied as the caller's own write, as `cherry-pick` applies one, with that version as the ancestor and its parent as the applied trie, recorded as a new version whose parent is the current head. To revert a merge version the caller must name the parent. — **Home:** REVISION §4.4.16.
*Not to be confused with:* Not the history extension's rollback, which restores one path; revert works across every path the version touched and adds to the version DAG rather than rewriting it.

*See also:* [cherry-pick](#cherry-pick), [merge](#merge), [version-transcription operation](#version-transcription-operation)

<a id="revision-extension"></a>
### revision (extension)

*Also:* revision extension, system/revision handler

*(EXTENSION-REVISION)* The extension that adds versioning, merge and peer-to-peer synchronization to entity trees: a DAG of versions per prefix, each path decided by its own writes, conflicts recorded in the version, and a transfer protocol, built on the tree extension. Its handler is at `system/revision` and is named `version` in its manifest. — **Home:** REVISION §1.
*Not to be confused with:* Not the history extension: history records every individual write to a path; revision records whole-prefix states as versions.

*See also:* [prefix](#prefix), [merge](#merge), [transfer protocol](#transfer-protocol)

<a id="revision-config"></a>
### revision config

*Also:* per-prefix configuration entity, revision configuration, system/revision/config

1. *(EXTENSION-REVISION)* The revision extension's per-prefix configuration entity: which subtree is versioned, what it excludes, whether auto-versioning is on, and the merge order. It is stored in the prefix's revision metadata. — **Home:** REVISION §2.4. ***Definition owed.***

2. *(EXTENSION-REVISION)* The per-prefix `system/revision/config` entity, bound at `system/revision/{H}/config`, that sets how a prefix is versioned: its absolute prefix, the path and type excludes, whether writes auto-version, the merge order, and related settings. It is written through the config operation. — **Home:** REVISION §2.4. ***Definition owed.***

*See also:* [auto-version](#auto-version), [`merge_order`](#mergeorder), [nested prefix](#nested-prefix), [merge configuration](#merge-configuration)

<a id="revocation"></a>
### revocation

*Also:* revoked, self-revocation, authority revocation, system/registry/revocation, revoke-request

1. *(core)* Making a capability stop authorizing by writing a revocation marker at `system/capability/revocations/{hex(h)}` for its content hash. A capability is revoked when a marker exists for its hash or for the hash of any link in its chain; markers are the only revocation authority. — **Home:** core §5.1.
   *Not to be confused with:* Not deleting or unbinding the capability: its storage path is an index, and a missing path proves nothing. Not a certificate revocation list.

2. *(EXTENSION-IDENTITY)* In the identity extension: a signed `revocation` attestation (owned by the attestation extension) that retracts another attestation. Identity counts a quorum's revocation of a cert only where that quorum is the reader's own anchor; an issuer revoking its own attestation always counts. — **Home:** IDENTITY §4.6.
   *Not to be confused with:* Not the core's revocation marker for a capability; an identity event writes no marker at the peers that hold capabilities.

3. *(EXTENSION-REGISTRY)* Of a registry binding: a signed statement by the binding's own authority that it must no longer be used, carried as a `system/registry/revocation` entity naming the binding hash or as a supersedes-chain entry. Resolution must exclude a binding with a verified revocation; for a remote registry it is found through a by-target index, where presence proves revocation and absence proves nothing. — **Home:** REGISTRY §3.1, §6a.6.
   *Not to be confused with:* Not a capability revocation marker, and not a CRL or OCSP check: a revocation an origin withholds is undetectable, and the binding's ttl is the only bound on it.

4. *(core)* The longest time, in milliseconds, a peer commits to between a revocation marker becoming observable at its source and this peer observing it. A peer in cross-peer capability flows must declare a finite one. — **Home:** core §5.10.

*See also:* [revoke](#revoke), [capability](#capability), [supports_revocation](#supportsrevocation), [chain](#chain), [revocation exposure window](#revocation-exposure-window), [anchor](#anchor), [revoke_attestation](#revokeattestation), [identity-retirement](#identity-retirement), [revocation marker](#revocation-marker), [withheld revocation](#withheld-revocation)

<a id="revocation-exposure-window"></a>
### revocation exposure window

*(core)* How long a revoked capability can still be accepted at a peer, `min(TTL_granularity, B)` where B is the peer's declared propagation bound. — **Home:** core §5.10.

*See also:* [revocation](#revocation)

<a id="revocation-marker"></a>
### revocation marker

*(core)* An entity at `system/capability/revocations/{hex(hash)}`; its presence for any link of a chain makes that capability revoked. — **Home:** core §5.1.

<a id="revoke"></a>
### revoke

1. *(core)* The capability handler operation that marks one capability token invalid by writing a revocation marker for it. Other operations that revoke (such as role unassignment) also write a marker. — **Home:** core §6.2.

2. *(EXTENSION-GROUP)* In the group extension, revoking a member entry or an acting-on-behalf-of attestation means deleting it from the group's tree; no marker records the withdrawal. — **Home:** GROUP §6.6. ***Definition owed.***
   *Not to be confused with:* Not core revocation: no revocation marker is written, capabilities are unaffected, and a holder of an earlier copy has no way to learn of the withdrawal.

*See also:* [revocation](#revocation), [capability handler](#capability-handler), [remove_member](#removemember), [acting-on-behalf-of attestation](#acting-on-behalf-of-attestation), [dissolve](#dissolve)

<a id="revokeattestation"></a>
### revoke_attestation

*(EXTENSION-IDENTITY)* The identity operation that removes an attestation's tree binding at this peer. It signs and propagates nothing; for a controller it also marks revoked every controller capability this peer names for that controller. — **Home:** IDENTITY §14.5.
*Not to be confused with:* Not a signed revocation and not `identity-retirement`: it is a local binding removal.

*See also:* [revocation](#revocation), [identity-retirement](#identity-retirement)

<a id="rl2"></a>
### RL2

*Also:* synthetic cap

*(EXTENSION-ROLE)* The one authority check the role extension makes: whatever an operation would mint, built as a synthetic capability, must be an attenuation of the caller's presented capability, each read in its own frame. If any grant is not covered the operation fails `403 scope_exceeds_authority` and nothing is minted. — **Home:** ROLE §4.3.

*See also:* [attenuation](#attenuation), [assigner / assignee](#assigner-assignee), [grant derivation](#grant-derivation)

<a id="role"></a>
### role

*Also:* role definition, named grant bundle

*(EXTENSION-ROLE)* A named set of capability grant entries within a context, stored as a role definition at `system/role/{context}/{name}`. Assigning a peer to the role means issuing it those grants; the role adds names and grouping over capabilities and enforces nothing itself. — **Home:** ROLE §1.
*Not to be confused with:* Not a role in role-based access control checked at access time: access is still decided by the capabilities issued, not by looking up the role.

*See also:* [role assignment](#role-assignment), [context](#context), [template variable](#template-variable), [role handler](#role-handler), [grant derivation](#grant-derivation)

<a id="role-assignment"></a>
### role assignment

*Also:* assignment

*(EXTENSION-ROLE)* An entity binding a peer to a role within a context, stored at `system/role/{context}/assignment/{peer_id_hex}/{role_name}`. The (peer, role) pair is its key, so one peer may hold several roles in the same context at once. — **Home:** ROLE §2.2.
*Not to be confused with:* Not a group membership or account record: it carries no authority itself; the role-derived capabilities issued from it do.

*See also:* [role](#role), [role-derived capability](#role-derived-capability), [role handler](#role-handler), [context](#context)

<a id="role-handler"></a>
### role handler

*Also:* system/role, system/role:define, system/role:assign, system/role:unassign, system/role:exclude, system/role:unexclude

*(EXTENSION-ROLE)* The handler at `system/role` that is the proper entry point for role definitions, assignments, exclusions and delegations, through `define`, `assign`, `unassign`, `exclude`, `unexclude`, `re-derive` and `delegate`. Going through it runs RL2, the re-derive cascade and the exclusion sweep; a raw tree write does not. — **Home:** ROLE §4.

*See also:* [role](#role), [RL2](#rl2), *re-derive*, *member-to-member delegation*, [exclusion](#exclusion), [capability discipline](#capability-discipline)

<a id="role-derived-capability"></a>
### role-derived capability

*Also:* role-derived cap, role-derived token

*(EXTENSION-ROLE)* A capability minted from a role assignment: a root capability (no parent) granted by the local peer to the assignee, stored at `system/capability/grants/role-derived/{context}/{peer_id_hex}/{token_hash}`. Its authority is checked once, at issue, by RL2; it is ended only by a revocation marker, and storing any capability on that path subjects it to the role's exclusion sweep. — **Home:** ROLE §5.1. ***Definition owed.***

*See also:* [root capability](#root-capability), [RL2](#rl2), [derived-token link](#derived-token-link), [three-layer exclusion model](#three-layer-exclusion-model), [token lifetime](#token-lifetime)

<a id="rollback"></a>
### rollback

*Also:* system/history:rollback

*(EXTENSION-HISTORY)* The history handler's operation that rebinds a path to an entity the path held before. The hash must appear in the path's transition chain and the caller needs put on the path; the rollback is itself an ordinary write, recorded in history. — **Home:** HISTORY §4.3.2, §7.5.
*Not to be confused with:* Not a transaction rollback: one path, one new write; on another peer's namespace it changes only the local cached copy.

*See also:* [history](#history), [dual capability check](#dual-capability-check), [domain refusal](#domain-refusal)

<a id="root"></a>
### root

*Also:* root entity, universal tree root, root expression, root expression path, subgraph root, trie root

1. *(core)* The primary entity of an envelope. Its type decides how the receiving peer treats the frame: an EXECUTE is a request, an EXECUTE_RESPONSE a response. — **Home:** core §3.1.

2. *(core)* The universal tree root, written as the leading `/` of an absolute path. Beneath it, the first segment is a peer id. — **Home:** core §1.4.

3. *(EXTENSION-COMPUTE)* Of a compute subgraph: the root expression, the expression at the top of the graph. Its tree path, the root expression path, is the subgraph root, against which relative paths resolve and under which data, helpers and results sit. — **Home:** COMPUTE §2.1.

4. *(EXTENSION-REVISION)* Of a version: the `root` field of a version entry, the hash of the trie root node capturing the prefix's exclude-filtered state. Together with the parents it is the version's identity. — **Home:** REVISION §2.1.
   *Not to be confused with:* Not the tracked root at `system/tree/root/{prefix}`: that carries no exclude filter, and during a merge the head's root is a claim the live tree reaches only after the last binding lands.

5. *(EXTENSION-TREE)* Of a trie or snapshot: the top trie node, whose content hash identifies the whole binding set; a snapshot is a typed wrapper around it. — **Home:** TREE §3.1.

*See also:* [envelope](#envelope), [capability](#capability), [chain](#chain), [absolute path](#absolute-path), [entity](#entity), [signed root](#signed-root), [root capability](#root-capability), [structural root](#structural-root), [subgraph](#subgraph), [relative path](#relative-path)

<a id="root-capability"></a>
### root capability

*(core)* One with no `parent`, where a delegation chain begins. Its granter must be the local peer (for a multi-signature root, the local peer must be one of the signers and must have signed). — **Home:** core §5.5.
*Not to be confused with:* Not a root CA or superuser credential: a root capability is trusted only by the peer that granted it.

*See also:* [root](#root)

<a id="root-structure"></a>
### root structure

*Also:* peer-namespaced, relaxed

*(EXTENSION-TREE)* How a tree organizes its paths: `peer-namespaced`, where every path begins with a peer id as in the core tree, or `relaxed`, where trees for internal computation or staging may use other root conventions. — **Home:** TREE §2.1.

*See also:* [tree](#tree), [non-default tree](#non-default-tree)

<a id="rotation"></a>
### rotation

*Also:* handoff, recovery

*(EXTENSION-IDENTITY)* Replacing the key that holds a cert's function. There are two kinds: a handoff, dual-signed by the old and new keys while the old key is available, and a recovery, signed K-of-N by the quorum when it is not. Either keeps the target's function. — **Home:** IDENTITY §4.2. ***Definition owed.***

*See also:* [identity-rotation-handoff](#identity-rotation-handoff), [identity-rotation-recovery](#identity-rotation-recovery), [identity-retirement](#identity-retirement), [target_cert](#targetcert)

<a id="round"></a>
### round

*Also:* round_id, straggler, stale_round

*(EXTENSION-CONTINUATION)* One generation of a join's slot filling, between resets. With completion policy, the join carries `round_id`, which starts at 0 and increases on every reset or fire; a slot sent for any other round (a straggler) is dropped with a marker and a `stale_round` reply. — **Home:** CONTINUATION §3.5a. ***Definition owed.***

*See also:* [join](#join), [completion policy](#completion-policy), [slot](#slot)

<a id="route-demux"></a>
### route demux

*Also:* peers.list

*(EXTENSION-NETWORK)* How a serving peer's single HTTP listener sorts requests by first path segment, in order: literal content, literal manifest, peers.list (the listing of all peers it holds), otherwise a segment that parses as a peer id means a tree read; POST to the EXECUTE path is a live request; anything else is 404. — **Home:** NETWORK §6.5.6.

*See also:* [reserved words (serving-mode demux)](#reserved-words-serving-mode-demux), [serving mode](#serving-mode), [three-prefix URL space](#three-prefix-url-space)

<a id="route-table"></a>
### route table

*Also:* routing table, system/route

*(EXTENSION-ROUTE)* A peer's stored set of signed `system/route` entities, each saying that to reach a destination (or any, `*`) the next hop is a given peer or delivery is here. A relay reads it only when a forward request carries no source route. — **Home:** ROUTE §1.
*Not to be confused with:* Not an IP routing table: peer ids have no prefix structure, so a route matches one destination exactly or is the default.

*See also:* [next hop](#next-hop), [source route](#source-route), [forwarding plane](#forwarding-plane), [resolve_next_hop](#resolvenexthop)

<a id="row"></a>
### row

*Also:* row 1, row 2, row 3

1. *(core)* One of the three rows of the handler authority table. Row 1: an access in service of a caller's request, checked against the principal's capability with the handler's serve bound as ceiling. Row 2: an access on the handler's own behalf, checked against the handler's own grant. Row 3: a peer-root dispatch, not checked. — **Home:** core §6.8.

2. *(core)* An item of the conformance floor list (§9.1). Many rows are restatements and name the section that is their normative home. — **Home:** core §9.1. ***Definition owed.***

3. *(core)* A row of the threat-model table: one security property. A specification that relies on a property cites its row. — **Home:** core §1.12. ***Definition owed.***

*See also:* [serve bound](#serve-bound), [restatement](#restatement), [confused deputy](#confused-deputy)

<a id="runnable-body"></a>
### runnable body

*(core)* What a resolved handler needs to run here: a language-native body bound to it, or an `expression_path` naming an expression of a kind this peer can evaluate. A handler with none answers `501 unsupported_operation`. — **Home:** core §6.1. ***Definition owed.***

*See also:* [handler](#handler)

<a id="s-section"></a>
## S

<a id="same-peer-delivery"></a>
### same-peer delivery

*Also:* cross-peer delivery

*(EXTENSION-SUBSCRIPTION)* How a notification's delivery is authorized depends on where the inbox is. Same-peer: the engine dispatches under its own grant for system/inbox, with no external caller, and needs no delivery token. Cross-peer: it presents the subscriber's stored deliver_token with its chain and signatures. — **Home:** SUBSCRIPTION §4.2, §10.

*See also:* [third-party delivery](#third-party-delivery), [autonomous](#autonomous)

<a id="satisfaction-mode"></a>
### satisfaction mode

*(core)* What can drive a conformance row: for example, whether a check can construct its input over the wire. A check must not be pinned to a row it cannot reach. — **Home:** core §3.3. ***Definition owed.***

*See also:* [conformance](#conformance), [check](#check), [row](#row)

<a id="scan-discovery"></a>
### scan (discovery)

*Also:* ScanResult, snapshot return, per-scan candidate-count ceiling, system/capability/discovery-scan

*(EXTENSION-DISCOVERY)* The discovery operation that finds candidates through a named backend. It returns an immediate snapshot of known candidates and also starts or refreshes a browse session that keeps candidates in the tree as peers arrive and leave. A snapshot over the per-scan ceiling says so (`truncated`), never cutting silently. — **Home:** DISCOVERY §3.0.

*See also:* [watchable prefix](#watchable-prefix), [candidate](#candidate)

<a id="scope"></a>
### scope

*Also:* path-scope, id-scope, compute/scope, scope binding, scope capture, captured environment, env, load_scope

1. *(core)* The `{include, exclude}` value on one dimension of a grant, saying which handlers, resources, operations or peers it covers. Path-valued dimensions use path-scope and are canonicalized before matching; identifier-valued ones use id-scope and match literally. — **Home:** core §3.6.
   *Not to be confused with:* Not an OAuth scope string: a scope here is a structured include/exclude set per grant dimension.

2. *(core)* The step of request verification at which the presented capability must cover the request's handler, operation, peer and resource (`check_permission`); failure is 403 capability_denied. — **Home:** core §5.2. ***Definition owed.***

3. *(EXTENSION-COMPUTE)* Of an evaluation: the names bound while an expression is evaluated, from enclosing let bindings and lambda parameters, which compute/lookup/scope reads. It never falls through to the tree. — **Home:** COMPUTE §2.1.
   *Not to be confused with:* Not a capability's scope; the same document uses both senses.

4. *(EXTENSION-QUERY)* Of a query (`allowances.scope` on a query grant): which entities `find` and `count` may return. Tree scope, the default, returns only entities bound at paths the caller's resources cover; content store scope (`"content_store"`) also returns entities not bound in the tree, authorized by the grant's required `type_scope`. — **Home:** QUERY §5.5.2.
   *Not to be confused with:* Not a widening by default: content store scope exposes entities not visible through the tree, so it needs the grant's `type_scope`.

5. *(EXTENSION-TREE)* Of a view tree: the scope compiled from a capability's grants (`compile_scope`) that answers, for each path, whether `get` or `put` is allowed. Its verdict must equal `check_caller_path`'s against both the request capability and the handler's serve bound; compiling is only an optimization. — **Home:** TREE §8.5.

*See also:* [grant](#grant), [canonicalize](#canonicalize), [max_scope](#maxscope), [subset-validation](#subset-validation), [kind](#kind), [closure](#closure), [evaluation scope](#evaluation-scope), [memoization](#memoization), [query grant constraints](#query-grant-constraints), [per-result capability filtering](#per-result-capability-filtering)

<a id="scoped-name"></a>
### scoped name

*Also:* unscoped, bare name, typed suffix, broad, narrow

*(EXTENSION-REGISTRY)* A name that carries one of three markers: an `@authority`, a `scheme:` prefix, or an enumerated typed suffix (today only `.eth`). A name with none is bare (unscoped). The user who types a scoped name has named which authority or naming system may see it. — **Home:** REGISTRY §4.1b, §4.1b.1.
*Not to be confused with:* Not a capability scope.

*See also:* [name-transmitting backend](#name-transmitting-backend), [resolver-config](#resolver-config)

<a id="seam"></a>
### seam

*Also:* dispatch-fallback seam, live-establishment seam, transport seam, registered policy

*(EXTENSION-NETWORK)* A named slot that the network extension calls at a fixed point in dispatch or liveness, which a higher extension fills with its own policy: the dispatch-fallback seam (store-and-forward) and the live-establishment seam (traversal). With nothing registered, behaviour is unchanged. — **Home:** NETWORK §10.2. ***Definition owed.***

*See also:* [outbound dispatch](#outbound-dispatch), [transport-error seam](#transport-error-seam), [punched connection](#punched-connection), [cross-peer seam](#cross-peer-seam)

<a id="secondary-index"></a>
### secondary index

*Also:* query index, index maintenance, index rebuild, implementation-level hook

*(EXTENSION-QUERY)* A derived lookup structure the query extension keeps beside the tree: the type, reverse hash, path link and field indexes, and zone summaries. They are implementation state, not entities in the tree, and can be rebuilt from the tree and content store. — **Home:** QUERY header.
*Not to be confused with:* Not an eventually consistent cache: after a write returns, queries must reflect it.

*See also:* [type index](#type-index), [reverse hash index](#reverse-hash-index), [path link index](#path-link-index), [field index](#field-index), [path-prefix zone summary](#path-prefix-zone-summary), [synchronous consistency](#synchronous-consistency)

<a id="secret"></a>
### secret

*(EXTENSION-SIGNALING)* The rendezvous key mode whose input is an agreed high-entropy string, used byte-exact, so anyone who knows it meets. It is only as strong as its entropy and is a light gate layered on, not a replacement for, capability-gated admission. — **Home:** SIGNALING §3.4.

*See also:* [mode](#mode), [tag](#tag), [admission](#admission), [byte-exact](#byte-exact)

<a id="secure-binding"></a>
### secure binding

*Also:* secure channel

*(core)* A channel binding that, on top of what every binding gives (a fresh binding value and whole transport messages), also gives confidentiality and integrity, order and no replay within the channel. No protocol guarantee rests on the binding; a secure one adds guarantees above them. — **Home:** core §4.0.
*Not to be confused with:* Not peer authentication: a secure binding does not establish who the other end is; session proofs do.

*See also:* [channel binding](#channel-binding), [session proof](#session-proof), [session](#session)

<a id="security-layers"></a>
### security layers

*(core)* The four places a request is checked: wire (envelope structure), session (mutual authentication and, on a secure binding, confidentiality), capability (handler, operation, peer and resource), and handler (domain rules and path checks). — **Home:** core §6.7.

<a id="security-properties"></a>
### security properties

*(core)* The numbered rows (P-1 to P-11) of the threat model, each a property the protocol provides under stated assumptions. A property with no row is not provided. — **Home:** core §1.12.

<a id="seed"></a>
### seed

*Also:* seed_contacts_cache, re-seed, seeded, seed path

1. *(EXTENSION-IDENTITY)* In the identity extension: to create a contact's cached entry for a handle from a quorum-publish. Only the head of the quorum's publish chain seeds it, and only if the handle itself signed that publish. — **Home:** IDENTITY §9.4.

2. *(EXTENSION-REGISTRY)* Of a stored registry configuration (issuer policy, resolver configuration): an initial value written out-of-band, by a CLI flag, a distribution package or a direct tree write. It becomes the stored entity and is never a second source the peer consults at request time. — **Home:** REGISTRY §6a.9.2.

*See also:* [root](#root), [self](#self), [bootstrap](#bootstrap), [authenticate](#authenticate), [status](#status), [key_type](#keytype), [seed policy](#seed-policy), [seed capability](#seed-capability), [seed table](#seed-table), [contacts entry](#contacts-entry)

<a id="seed-capability"></a>
### seed capability

*(core)* A root capability materialized from a seed policy entry at peer initialization, stored at `system/capability/policy/{key}`. After bootstrap, all dispatch runs under the seed capabilities. — **Home:** core §6.9a.0.

*See also:* [seed](#seed)

<a id="seed-policy"></a>
### seed policy

*(core)* A peer's declared mapping from identities to `(grantee_identity, scope, bounds)` entries, with a `default` entry for unnamed identities. The peer reads it at startup and derives authenticate-time grants from it. — **Home:** core §6.9a.

*See also:* [seed](#seed)

<a id="seed-table"></a>
### seed table

*(core)* The starting allocation table of a code registry, such as the content_hash_format codes or the key_type codes, with each code's status. — **Home:** core §1.5. ***Definition owed.***

*See also:* [seed](#seed)

<a id="select"></a>
### select

*Also:* result_transform.select

*(EXTENSION-CONTINUATION)* In a continuation transform, a map from new field names to dotted paths; it builds a new map holding the value found at each path. — **Home:** CONTINUATION §2.2.

*See also:* [extract](#extract), [dotted path](#dotted-path), [transform](#transform)

<a id="self"></a>
### self

*Also:* self entry, self-owner, system/peer/self/status

1. *(core)* The `self` entry of the seed policy: grantee is the peer's own identity and scope is everything under `/{peer_id}/*`. It is the owner capability, materialized at peer initialization. — **Home:** core §6.9a.0.

2. *(core)* The local peer's own status entity, `system/peer/self/status`, whose `phase` (starting, ready, draining) tells observers whether to expect responses. — **Home:** core §3.13.

*See also:* [seed](#seed), [peer-owner capability](#peer-owner-capability), [root](#root)

<a id="self-attenuation"></a>
### self-attenuation

*(core)* Delegation in which the new, narrower child capability goes to the caller itself: the grantee is always the caller's authenticated identity. `delegate` performs only this kind. — **Home:** core §3.6.

*See also:* [delegation](#delegation), [attenuation](#attenuation), [grantee](#grantee)

<a id="self-cap"></a>
### self-cap

*Also:* self-issued

*(core)* A capability whose grantee is its granter, such as a handler grant or a root capability a peer grants itself. — **Home:** core §5.5.

*See also:* [root](#root), [grantee](#grantee), [granter](#granter)

<a id="self-certifying"></a>
### self-certifying

*Also:* self_certifying

1. *(EXTENSION-REGISTRY)* The binding kind, backend and trust-anchor variant for a name that is itself the peer id. Such a binding has no issuer signature; it is checked by confirming that the name decodes as a valid peer id. `did:key:` names are resolved the same way. — **Home:** REGISTRY §3, §2.4.
   *Not to be confused with:* Close to self-certifying names that embed a key hash in a path, but here the name is exactly the peer-id string.

2. *(EXTENSION-RELAY)* Of a signed entity such as an inbox-relay declaration: verifiable by anyone from its signature against the identity it names, so it can be served by a party nobody trusts. — **Home:** RELAY §3.5. ***Definition owed.***

*See also:* [target_peer_id](#targetpeerid), [trust anchor](#trust-anchor), [peer id](#peer-id), [holder](#holder), [inbox-relay declaration](#inbox-relay-declaration)

<a id="self-consistency"></a>
### self-consistency

*(core)* An entity's `content_hash` equals the hash of its own `{type, data}`. It is half of entity fidelity; the other half is resolution integrity, never trusting an entity under an address not checked against it. — **Home:** core §1.8.
*Not to be confused with:* Not proof that the entity is the one an address names: that is resolution integrity.

*See also:* [entity fidelity](#entity-fidelity), [resolution integrity](#resolution-integrity), [content hash](#content-hash)

<a id="self-describing"></a>
### self-describing

*Also:* self-description, non-self-describing

1. *(NTS)* Said of entities: each carries its type, and types are themselves entities in the tree, so an entity can be interpreted without outside context. — **Home:** NTS §1.6.

2. *(EXTENSION-REGISTRY)* Of a peer id: one whose digest is the public key itself, as in the Ed25519 identity-multihash form, so the key can be read from the peer id. For a form that is not, such as SHA-256-form or Ed448, a resolver-chain entry must carry the key explicitly. — **Home:** REGISTRY §6a.5. ***Definition owed.***
   *Not to be confused with:* Not the core sense of an entity carrying its own type.

*See also:* [entity](#entity), [type](#type), [tag](#tag), [self-describing CBOR](#self-describing-cbor), [peer id](#peer-id), [SHA-256-form](#sha-256-form), [trust anchor](#trust-anchor)

<a id="self-describing-cbor"></a>
### self-describing CBOR

*(CBOR)* CBOR tag 55799, a marker at the start of a file. It may be used for file storage and must not appear in protocol messages. — **Home:** CBOR §6.3.

*See also:* [self-describing](#self-describing)

<a id="self-poll-default-grant"></a>
### self-poll default grant

*(EXTENSION-RELAY)* A default grant a peer running Mode S should install on first install, letting every peer poll the relay namespace equal to its own peer id, so a reconnecting destination can collect its fallback inbox with no operator action. It opens no other peer's namespace. — **Home:** RELAY §5.5.

*See also:* [relay-side capability](#relay-side-capability), [Mode S fallback](#mode-s-fallback), [namespace](#namespace)

<a id="self-referential"></a>
### self-referential

1. *(core)* Said of two bootstrap handlers: the tree handler's manifest is in the tree and readable through itself, and the handlers handler appears in its own index. — **Home:** core §6.9.

2. *(NTS)* Said of the type `system/type`, which defines itself; the circle is broken by treating the bootstrap types as built in. — **Home:** NTS §2.6.

*See also:* [bootstrap](#bootstrap), [bootstrap types](#bootstrap-types)

<a id="semantic-anchor"></a>
### semantic anchor

*(EXTENSION-CONTENT)* What says how a blob should be interpreted. The blob carries none; it is carried by a referencing entity or by a descriptor. — **Home:** CONTENT §2.3. ***Definition owed.***

*See also:* [anchor](#anchor)

<a id="semantic-validation"></a>
### semantic validation

*(core)* Checking that an entity is a well-formed instance of its type and meets the rules the owning handler enforces. The tree's `put` does not do it; it checks only that the input is an entity. — **Home:** core §6.3. ***Definition owed.***

*See also:* [structural validation](#structural-validation), [put](#put), [tree handler](#tree-handler)

<a id="sender-receiver-content-transfer"></a>
### sender / receiver (content transfer)

1. *(EXTENSION-CONTENT)* In content transfer, the receiver is the peer fetching chunks and the sender the side that serves them. — **Home:** CONTENT §7.4. ***Definition owed.***

2. *(EXTENSION-CONTENT)* In the batching responsibility split, the reverse: the sender is the requesting peer issuing get calls and the receiver is the handler serving them. — **Home:** CONTENT §7.4. ***Definition owed.***

*See also:* [frame budget](#frame-budget), [streaming chunk fetch](#streaming-chunk-fetch)

<a id="sentinel"></a>
### sentinel

*Also:* NEVER_MATCH, sentinel rule, unspecified_error, constant sentinel

1. *(core)* NEVER_MATCH (`/never-match`), the value canonicalization returns for malformed input instead of an error. It matches nothing, which is safe in an include and unsafe in an exclude, so an unmatchable exclude must deny. — **Home:** core §5.4.

2. *(core)* A reserved literal key that is not a path form, such as the seed policy's `default` entry at `system/capability/policy/default`. — **Home:** core §6.9a.1. ***Definition owed.***

3. *(EXTENSION-CONTINUATION)* In a chain-error marker path: the one fixed value a coordinate is replaced by when it fails path-safety, with the original kept in the marker body. A constant used as a coordinate in place of a real chain id or step is not conformant. — **Home:** CONTINUATION §3.10.5.

*See also:* [canonicalize](#canonicalize), [exclude](#exclude), [fail-closed](#fail-closed), [seed](#seed), [chain-error marker](#chain-error-marker), [step_index](#stepindex)

<a id="seq"></a>
### seq

*Also:* rollback defense, seq floor

*(EXTENSION-NETWORK)* A publisher's counter on a transport set or signed root that must increase on every publish; a consumer rejects any record with a lower seq than it has accepted for that peer, keyed on the peer id alone. This is a rollback defense, not a freshness guarantee. — **Home:** NETWORK §6.5.1c.
*Not to be confused with:* Not proof of currency: a withholding origin and a publisher that has not republished look the same.

*See also:* [transport set](#transport-set), [predecessor](#predecessor)

<a id="serve-bound"></a>
### serve bound

*(core)* How far a caller may direct a handler, the manifest's `max_scope` when declared and otherwise the handler's own grant. It is the ceiling on accesses that serve a caller (row 1) and only narrows the principal's capability. — **Home:** core §3.7.
*Not to be confused with:* Not a permission the handler holds: the serve bound grants nothing.

<a id="server-role"></a>
### server role

*(EXTENSION-SIGNALING)* The signaling role of running the service: holding buckets with the pinned semantics, rate limiting an unwrapped surface, and publishing any reflection it serves. Optional for a conformant implementation. — **Home:** SIGNALING §2.1.

*See also:* [client role](#client-role), [deployment](#deployment), [bucket](#bucket)

<a id="servescope"></a>
### serve_scope

*Also:* served set, served-set scope, read authority, tree-face, content-face

*(EXTENSION-NETWORK)* The capability token a serving peer publishes to say which entities its unauthenticated http-poll routes answer for; every read is checked as if this token were the requester's capability. Knowing a hash (content) or a path (tree) is the only read authority on those routes. — **Home:** NETWORK §6.5.6.
*Not to be confused with:* Not the core's serve bound: no handler runs on this surface.

*See also:* [serving mode](#serving-mode), [published-set](#published-set), [whole-store](#whole-store), [presence oracle](#presence-oracle)

<a id="service-advertisement"></a>
### service advertisement

*Also:* system/registry/service-advertisement, services, pool, reflector, signaling, data_relay, inbox_relay

*(EXTENSION-REGISTRY)* A signed entity a deployment publishes in its registry zone listing the shared infrastructure peers need to connect: pools of reflector and signaling endpoints, and optionally data relays and a shared inbox relay. A resolve returns it in the result's `services` field; a tampered or expired one is discarded whole, and absence is a valid floor. — **Home:** REGISTRY §3b, §3b.1.
*Not to be confused with:* Not DNS-SD or mDNS service advertisement of one host's own services: it lists deployment-wide infrastructure.

*See also:* [rendezvous hash](#rendezvous-hash), [priority](#priority), [reflector](#reflector)

<a id="servicing-peer"></a>
### servicing peer

*Also:* servicing_peer

*(EXTENSION-CONTINUATION)* The peer that executes a continuation's dispatched request and therefore makes the delivery to `deliver_to`; the result `deliver_token` is granted to it. — **Home:** CONTINUATION §3.6.

*See also:* [deliver_to](#deliverto), [host peer](#host-peer)

<a id="serving-mode"></a>
### serving mode

*Also:* serving peer, serving surface, serving-peer projection

*(EXTENSION-NETWORK)* A live peer exposing the http-poll read routes (content, tree, manifest) from its own store on the same HTTP listener as its EXECUTE route. What it serves is a scoped slice of its local view, which may include cached copies of other peers' namespaces, and implies no authority over them. — **Home:** NETWORK §6.5.6.

*See also:* [serve_scope](#servescope), [route demux](#route-demux), [local view](#local-view)

<a id="session"></a>
### session

*Also:* session layer, session's peer, session resumption, maintenance session

1. *(core)* The authenticated exchange between two peers over one channel, established when the responder accepts `authenticate`. Once established it is symmetric: either peer may send an EXECUTE, and which end dialed confers no authority. — **Home:** core §4.1. ***Definition owed.***
   *Not to be confused with:* Not a login session: requests on it still verify by their own signature, audience and capability.

2. *(EXTENSION-NETWORK)* In the network extension: the durable relationship with one remote peer, identified by its peer id and kept in the tree, which outlives any one connection; subscriptions, pending deliveries and held capabilities belong to it. A new connection with the same peer id resumes it, but the authentication exchange still runs on every connection. — **Home:** NETWORK §6.1.
   *Not to be confused with:* Not TLS session resumption: no handshake is skipped on reconnection.

*See also:* [session proof](#session-proof), [secure binding](#secure-binding), [channel binding](#channel-binding), [authenticate](#authenticate), [carried request](#carried-request), [session state entity](#session-state-entity), [X-Entity-Session](#x-entity-session), [session-scoped](#session-scoped), [session_id](#sessionid)

<a id="session-establishment"></a>
### session establishment

*(core)* The session is established when the responder accepts the initiator's `authenticate`. Before it, the responder accepts only `authenticate` and what is pipelined behind it. — **Home:** core §4.1.

*See also:* [established / establishment](#established-establishment)

<a id="session-proof"></a>
### session proof

*Also:* session-proof, session binding

*(core)* A `system/protocol/connect/session-proof` entity each end signs with its identity key at connection setup. It names the end's role, its peer id, the channel's binding value, the channel, and its declarations, so it is valid only for this connection. — **Home:** core §4.6.

*See also:* [session](#session), [binding value](#binding-value), [authenticate](#authenticate), [hello](#hello)

<a id="session-state-entity"></a>
### session state entity

*Also:* system/peer/session, session entity, auth record, self-session

*(EXTENSION-NETWORK)* The entity at system/peer/session/{remote_peer_id} recording, for one remote peer, the capability this peer holds to dispatch to it and the handshake capability it minted in return. It survives disconnection and is the durable answer to whether a valid capability is already held; it records neither liveness nor reachability. — **Home:** NETWORK §6.6.
*Not to be confused with:* Not the state of a live connection, and not deleted on disconnect.

*See also:* [minted_capability](#mintedcapability), [session](#session), [per-peer set](#per-peer-set)

<a id="session-scoped"></a>
### session-scoped

*Also:* ephemeral, session-scoped local state

*(EXTENSION-NETWORK)* Lasting only for one connection attempt or live connection and never published as tree state; said of candidates, the observed address, the prefer-relay memo and a punched connection's mapping. — **Home:** NETWORK §6.7.3. ***Definition owed.***
*Not to be confused with:* Not tied to the durable session (the session state entity outlives connections): here 'session' means the connection.

*See also:* [candidate](#candidate), [prefer-relay memo](#prefer-relay-memo), [session](#session)

<a id="sessionid"></a>
### session_id

*Also:* settled session_id

*(EXTENSION-SIGNALING)* In the WebRTC substrate: a fresh random value of at least 16 bytes grouping one pairing's offer, answer and candidates within a shared key. A peer trickles candidates only under a session_id it has settled on, by answering or having its own offer accepted. — **Home:** SIGNALING §6.5.
*Not to be confused with:* Not a core session, nor a login session identifier.

*See also:* [nonce](#nonce), [trickle ICE](#trickle-ice), [offerer determination](#offerer-determination)

<a id="settled-state"></a>
### settled state

*Also:* settled, the cascade has settled

*(SYSTEM-COMPOSITION)* The state of the tree once every synchronous consumer of a write, including the writes those consumers made, has finished. Callers of an operation see only settled state, never the intermediate states that consumers observe during the cascade. — **Home:** SYSTEM-COMPOSITION §1.3.

*See also:* [emit pathway](#emit-pathway), [intermediate version](#intermediate-version)

<a id="sha-256-form"></a>
### SHA-256-form

*(core)* The peer id form (`hash_type` 0x01) whose digest is the SHA-256 of the public key's canonical encoding. It is the canonical form for key types whose public keys are too long to put in a path directly. — **Home:** core §1.5.

*See also:* [peer id](#peer-id), [size-cutoff principle](#size-cutoff-principle), [key_type](#keytype)

<a id="shallow-boundary"></a>
### shallow boundary

*Also:* shallow sync, truncated DAG, depth

*(EXTENSION-REVISION)* The oldest version received by a `fetch` limited by `depth`. Its parents may be missing locally, so later ancestor searches and merges that walk past it see a truncated DAG; shallow sync uses this so new peers fetch only recent history. — **Home:** REVISION §4.4.6.

*See also:* [fetch](#fetch), [common ancestor](#common-ancestor)

<a id="shape"></a>
### shape

*Also:* 3-key shape, 4-key shape, shape transition

*(EXTENSION-IDENTITY)* Which configuration an identity is in: the three-key default, where the controller is the handle, or the four-key advanced, where a separate identifier peer is. Storage paths do not depend on it at runtime. — **Home:** IDENTITY §4.2. ***Definition owed.***

*See also:* [three-key default](#three-key-default), [handle](#handle)

<a id="short-circuit"></a>
### short-circuit

*Also:* error short-circuit

*(EXTENSION-COMPUTE)* What an expression does when an operand it consumes is a compute/error: it returns that error at once instead of reading it. A value only placed, such as a store's payload or a collection element, is not consumed and does not short-circuit. — **Home:** COMPUTE §7.2.
*Not to be confused with:* Not only boolean short-circuiting: here it is error propagation, like NaN.

*See also:* [is_error](#iserror), [error-as-value](#error-as-value)

<a id="side-effect-handler"></a>
### side-effect handler

*Also:* maybe_issue_local_cap, maybe_issue_local_controller_cap, maybe_update_identifier_handle, handle_dual_sig_handoff, update_handle_cache_to, revoke_local_caps_for_attested, local capability effects

*(EXTENSION-IDENTITY)* A handler that `process_attestation` runs for an attestation's kind and function after it verifies, such as issuing a local capability for a new agent cert or moving a contacts entry on a rotation. One handler's failure does not affect the others; it is recorded as a controller event. — **Home:** IDENTITY §6.3. ***Definition owed.***
*Not to be confused with:* Not a core handler bound in the tree and called by EXECUTE: it is a step inside `process_attestation`.

*See also:* [process_attestation](#processattestation), [recovery_signal](#recoverysignal), [controller-event](#controller-event)

<a id="sign-agnostic"></a>
### sign-agnostic

*(EXTENSION-COMPUTE)* Of integer add, sub and mul: giving the same 64-bit result whether the operands are read as signed or unsigned, so these operations need no signedness. — **Home:** COMPUTE §2.2.

*See also:* [signed-default](#signed-default), [type-system annotation](#type-system-annotation)

<a id="signaling"></a>
### signaling

*Also:* signaling service, signaling provider, signaling node

*(EXTENSION-SIGNALING)* Helping two peers that cannot reach each other set up a direct connection through a mutually reachable third party that carries an opaque exchange between them; also the extension and the deployed service that do this. — **Home:** SIGNALING §1. ***Definition owed.***
*Not to be confused with:* Broader than WebRTC's offer/answer exchange and unrelated to telephony call control.

*See also:* [carrier](#carrier), [initiator / responder](#initiator-responder), [handshake role](#handshake-role), [rendezvous](#rendezvous), [signaling role](#signaling-role), [client role](#client-role), [server role](#server-role)

<a id="signaling-role"></a>
### signaling role

*Also:* initiator / responder

*(EXTENSION-SIGNALING)* Whether a peer is the initiator or the responder of a signaling exchange, settled during the carrier exchange before any socket exists, so both peers already agree on it. — **Home:** SIGNALING §7.4.1.

*See also:* [signaling](#signaling), [handshake role](#handshake-role), [carrier](#carrier)

<a id="signature"></a>
### signature

*Also:* how a signature is found, system/signature

1. *(core)* The signature value itself, computed over the full content hash, format code included, so it is bound to the hash format. — **Home:** core §7.3.

2. *(core)* By scanning the envelope's `included` map for a `system/signature` whose `target` equals the signed entity's content hash. Locating a candidate this way never decides whether it is valid; it must verify under the expected signer's key. — **Home:** core §3.5.
   *Not to be confused with:* Not a signature field on the message: signatures are detached and located by hash.

3. *(core)* The one predicate for whether a named signer signed a target. It holds when any candidate signature in the envelope's `included` with that target and signer verifies. — **Home:** core §5.2.

*See also:* [signer](#signer), [signed root](#signed-root), [content hash](#content-hash), [included](#included), [keep](#keep), [signature handler](#signature-handler)

<a id="signature-handler"></a>
### signature handler

*(core)* The handler whose `keep` stores a signature at its fixed pointer and stores nothing that does not verify. Required only of a peer that hosts a handler that keeps a signature. — **Home:** core §6.2.

*See also:* [signature](#signature)

<a id="signature-topology"></a>
### signature topology

*Also:* sig topology, signing pattern, single-sig, dual-sig, K-of-N

*(EXTENSION-IDENTITY)* The signing pattern an identity attestation must have, chosen from its kind, function and issuer: K-of-N from the quorum, a single signature from its `attesting` key, or dual-signed by the old and new keys of a handoff. — **Home:** IDENTITY §3.6. ***Definition owed.***

*See also:* [mode](#mode), [quorum](#quorum), [identity-rotation-handoff](#identity-rotation-handoff)

<a id="signed-root"></a>
### signed root

*(core)* The part of a request its signature covers: the envelope's root. The `included` map is outside it, so whoever can add to `included` chooses what is there. — **Home:** core §5.2. ***Definition owed.***

*See also:* [root](#root), [included](#included), [signature](#signature)

<a id="signed-blob"></a>
### `signed-blob`

*Also:* bucket-bound, detached signature, entity:sigblob:v1, envelope a bucket holds, inner_content_hash, signed deposit, signing_input, system/signaling/signed-blob

1. *(EXTENSION-SIGNALING)* The envelope a rendezvous bucket holds: the coordination entity's bytes verbatim, the signer's public key, the signer's peer-id, and a detached signature, so a stranger can verify it with no lookup or prior contact. The signature covers the rendezvous key, so it cannot be replayed into another bucket. — **Home:** SIGNALING §6.3.
   *Not to be confused with:* Not a signature stored at the invariant pointer: at rendezvous time there is no session or tree.

2. *(EXTENSION-SIGNALING)* The envelope a signaling bucket holds: the coordination entity's bytes verbatim, the signer's public key, the signer's peer id and a detached signature, so a stranger can verify it with no lookup or prior contact. The signature covers the rendezvous key, so the envelope cannot be replayed into another bucket. — **Home:** SIGNALING §6.3.
   *Not to be confused with:* Not a signature stored at the invariant pointer: at rendezvous time there is no session or tree.

3. *(EXTENSION-SIGNALING)* Its verification: derive the peer id from the public key and require it to equal `signer` (`unusable_key`), require `signer` to equal any initiator or responder claim (`signer_mismatch`), then verify the signature over the signing input (`bad_signature`). — **Home:** SIGNALING §6.3.

*See also:* [bucket](#bucket), [deposit](#deposit), [rendezvous](#rendezvous), [signature](#signature)

<a id="signed-default"></a>
### signed-default

*Also:* numeric-intent

*(EXTENSION-COMPUTE)* The rule that integer div, mod and compare read operands as signed unless the operand is directly a numeric-cast to uint. Unsigned intent survives only when the cast is the operation's direct operand; any let, if, lookup or field in between drops it. — **Home:** COMPUTE §2.2.

*See also:* [sign-agnostic](#sign-agnostic), [type-system annotation](#type-system-annotation)

<a id="signed-root-closure"></a>
### signed-root closure

*Also:* served closure

*(EXTENSION-NETWORK)* Everything reachable by hash link from a publisher's signed root — the trie root, every interior node, every leaf-bound content hash — plus the root entity and its signature. A publisher that advertises a signed pointer must serve or upload all of it, following the current root, so a consumer can walk from the root. — **Home:** NETWORK §6.5.6.

*See also:* [signed root](#signed-root), [content-only mirror](#content-only-mirror), [maximum convergence delay](#maximum-convergence-delay)

<a id="signedpointer"></a>
### signed_pointer

*Also:* signed pointer, signed mutable root pointer

*(EXTENSION-NETWORK)* A field of an http-poll profile giving the tree path of the signed root the origin asserts (system/peer/published-root). It is not a URL: the root is fetched from manifest_url_prefix, and a consumer must not join signed_pointer onto the origin. — **Home:** NETWORK §6.5.3.

*See also:* [three-prefix URL space](#three-prefix-url-space), [signed-root closure](#signed-root-closure)

<a id="signer"></a>
### signer

*Also:* signers, signer set

1. *(core)* The `signer` field of a signature: the hash of the signer's peer entity. The signer's key type, bound by its identity, says which algorithm verifies it. — **Home:** core §3.5. ***Definition owed.***

2. *(core)* The `signers` of a multi-signature granter: the N peers of a K-of-N root capability, K of whom must sign. — **Home:** core §3.6.

*See also:* [signature](#signature), [multi-granter](#multi-granter), [root](#root), [key_type](#keytype), [statement](#statement)

<a id="signer-resolution-mode"></a>
### signer-resolution mode

*Also:* concrete, concrete-peer-ID style, identity-resolved, identity-resolved style, signer reference style, signer_resolution, signers

1. *(EXTENSION-GROUP)* How a quorum's signer list is read, chosen by its `signer_resolution` field. In concrete style each entry is a fixed keypair, so a member's key rotation needs a quorum update; in identity-resolved style each entry names a member identity, resolved at verification time to its currently certified controller's key. — **Home:** GROUP §5.6.

2. *(EXTENSION-QUORUM)* How a quorum's `signers` entries become the keys whose signatures count. In the default `concrete` mode each entry is a specific peer identity hash; other extensions register further modes, such as identity's `identity-resolved`. — **Home:** QUORUM §5.1. ***Definition owed.***

*See also:* [quorum](#quorum), [identity-resolved](#identity-resolved), [mode](#mode), [controller-cert reachability](#controller-cert-reachability), [governance](#governance)

<a id="silent-drop"></a>
### silent drop

*Also:* delivery observability invariant

*(EXTENSION-INBOX)* A `receive` the dispatch layer accepted that leaves no trace: no stored write-ahead entity, no chain-error marker, and no synchronous error response. Every accepted `receive` must produce one of the three; producing none is a conformance failure. — **Home:** INBOX §3.6.

*See also:* [receive](#receive), [write-ahead processing](#write-ahead-processing), [inbox](#inbox)

<a id="silent-never-meet"></a>
### silent never-meet

*Also:* never meet

*(EXTENSION-SIGNALING)* The failure in which two peers, each self-consistent, derive or reach different keys or providers and simply never find each other, with nothing reporting an error. Most of this extension's MUSTs exist to prevent it. — **Home:** SIGNALING §3.1. ***Definition owed.***

*See also:* [rendezvous](#rendezvous), [byte-exact](#byte-exact), [single-impl-invisible](#single-impl-invisible), [validation gate](#validation-gate)

<a id="simple-value"></a>
### simple value

*(CBOR)* A CBOR major-type-7 special value. Canonical form (ECF) admits only `false`, `true` and `null`; `undefined` and every other simple value are refused. — **Home:** CBOR §3.5.
*Not to be confused with:* Narrower than in CBOR: most simple values CBOR allows are not valid here.

*See also:* [ECF (Entity Canonical Form)](#ecf-entity-canonical-form)

<a id="simultaneous-open"></a>
### simultaneous open

*Also:* TCP simultaneous-open, both sides fire outbound

*(EXTENSION-SIGNALING)* The punch's final step: both peers send to each other's server-reflexive address at the agreed time; each outbound packet opens its own NAT mapping, so the other's packet then gets through. Both must dial outbound; listening alone opens no hole. — **Home:** SIGNALING §7.1.
*Not to be confused with:* Not a TCP client/server connect: neither side is passive.

*See also:* [punch](#punch), [fire_at](#fireat), [mapping](#mapping), [racing-socket tie-break](#racing-socket-tie-break), [handshake role](#handshake-role)

<a id="since-fetch"></a>
### since (fetch)

*Also:* watermark, start_at, walk anchor, cursor

*(EXTENSION-REVISION)* The `fetch` parameter naming the latest version the caller already has: an exclusive watermark, so only newer versions come back. `log` does not accept it; `log` takes `start_at`, an inclusive anchor from which it lists that version and older ones. — **Home:** REVISION §4.4.2.
*Not to be confused with:* Not a timestamp: it is a version hash.

*See also:* [fetch](#fetch)

<a id="single-active-value"></a>
### single active value

*Also:* accept-set

*(core)* One of two kinds of negotiated hello field. A single active value is one value chosen for the session, the first match in the initiator's order (e.g. `hash_formats`). An accept-set is a set of accepted values, used when the field is tied to a peer's keypair (e.g. `key_types`). — **Home:** core §4.5.

*See also:* [hello](#hello), [negotiation](#negotiation)

<a id="single-exchange-completion"></a>
### single-exchange completion

*(EXTENSION-SIGNALING)* The validation gate's requirement that a channel open within a fixed, small number of offer deposits per side per establishment, set by the exchange-attempt budget and named per substrate. Opening by many independent tries fails the gate. — **Home:** SIGNALING §11.5.

*See also:* [validation gate](#validation-gate), [deposit](#deposit), [exchange](#exchange)

<a id="single-flight-establishment"></a>
### single-flight establishment

*Also:* coalesce, in-flight establishment

*(EXTENSION-NETWORK)* At most one live-establishment attempt that contacts a third party may be in flight per target peer; other triggers for the same peer wait for its result instead of starting their own. — **Home:** NETWORK §10.3.

*See also:* [seam](#seam), [punched connection](#punched-connection)

<a id="single-format-network"></a>
### single-format network

*(core)* A network in which every peer uses the same home format, so all share one content address space. It is the recommended deployment. — **Home:** core §1.2.

*See also:* [home format](#home-format), [content hash](#content-hash), [dedup](#dedup)

<a id="single-impl-invisible"></a>
### single-impl-invisible

*(EXTENSION-SIGNALING)* Of a requirement: unable to fail in a test where both ends are the same implementation, because both make the same choice; only a cross-implementation run exposes a divergence. — **Home:** SIGNALING §6.5. ***Definition owed.***

*See also:* [loopback blindness class](#loopback-blindness-class), [silent never-meet](#silent-never-meet), [validation gate](#validation-gate)

<a id="single-trust-domain-topology"></a>
### single-trust-domain topology

*Also:* hash secrecy, security floor, default-everything

*(EXTENSION-CONTENT)* An opt-in deployment of the system content handler with one namespace and broad grants: ingest only writes the content store, and get returns any hash to any caller holding a capability, so protection is capability-checked dispatch plus not knowing the hash. It is only for callers all at the same trust level and must never be the default. — **Home:** CONTENT §6.4.1.
*Not to be confused with:* Not a safe default for a single peer serving others: it is defined by the callers being equally trusted, not by how many machines there are.

*See also:* [namespace-scoped topology](#namespace-scoped-topology)

<a id="size-cutoff-principle"></a>
### size-cutoff principle

*(core)* The rule for a key type's canonical peer id form: identity-form (the raw key) for public keys of 32 bytes or less, a hash form for longer keys. — **Home:** core §1.5.

*See also:* [peer id](#peer-id), [SHA-256-form](#sha-256-form), [key_type](#keytype)

<a id="skew"></a>
### skew

*Also:* clock skew, declared skew, S, skew_ms

*(core)* The verifier's tolerance for clock difference between peers, written S: at most 300 s, recommended 30 s, declared in the peer's documentation and in its `hello` as `skew_ms`. A time-bounded statement such as a capability is valid when start − S ≤ now < end + S. — **Home:** core §5.5.
*Not to be confused with:* Not a clock-synchronization protocol: peers' clocks are never synchronized; S only widens the validity interval at both ends.

*See also:* [validity](#validity), [expires_at](#expiresat), [hello](#hello)

<a id="slot"></a>
### slot

*Also:* join slot, delivered-error slot

1. *(NTS)* A position in an entity's data that a field spec types. The field's `type_ref` says what the slot holds: a bare value, a bare value record, or a materialized entity `{type, data, content_hash}`. — **Home:** NTS §2.8. ***Definition owed.***
   *Not to be confused with:* Not a storage slot. Core also says 'slot' for a position in a code table and for the `code` member of a response.

2. *(EXTENSION-CONTINUATION)* In a join: one named position in `expected`. A result arrives at the join's child path of that name and fills the slot once per round; a delivered error response also fills it, with its status kept. — **Home:** CONTINUATION §2.3.

3. *(EXTENSION-IDENTITY)* In the identity extension: the path where a controller's capability is bound, one per controller. A later mint binds over the earlier one, so a slot shows the last cap minted, not every cap the peer granted. — **Home:** IDENTITY §6.0e.
   *Not to be confused with:* Not the core's slot, a typed position in an entity's data.

*See also:* [core/entity](#core-entity), [join](#join), [round](#round), [controller cap](#controller-cap)

<a id="small-content-optimization"></a>
### small content optimization

*Also:* inline threshold

*(EXTENSION-CONTENT)* A handler should put a blob's chunks in the same response as the blob when its `total_size` is at most 64 KiB, so small content needs one round trip; above that the caller fetches chunks separately. — **Home:** CONTENT §4.3.

*See also:* [get-request](#get-request), [blob](#blob), [included](#included)

<a id="snapshot"></a>
### snapshot

*Also:* system/tree/snapshot, system/tree:snapshot

*(EXTENSION-TREE)* A content-addressed capture of a tree's bindings under a prefix at one moment: a small entity holding only the hash of the root trie node. The same bindings give the same snapshot on any peer; it carries no prefix or location. — **Home:** TREE §3.1.
*Not to be confused with:* Not a copy of the entities or a backup: entities and trie nodes live in the content store. 'Snapshot isolation' in TREE §3.6 is the database sense.

*See also:* [trie](#trie), [diff](#diff), [merge](#merge), [extract](#extract), [prefix](#prefix)

<a id="snapshot-manifest"></a>
### snapshot manifest

*Also:* path_index, predecessor, verify_manifest

*(EXTENSION-SUBSTITUTE)* An optional, signed map from paths to content hashes that an HTTP publisher posts so consumers can resolve a path without already knowing its hash. It must be signed by the source peer; a consumer keeps the highest sequence number seen and refuses an older one. Publishers upload content first and the manifest last. — **Home:** SUBSTITUTE §7.2.
*Not to be confused with:* Not a replacement for content descriptors; a publisher may use descriptors, a manifest, or both.

*See also:* [endpoint](#endpoint), [freshness](#freshness), [seq](#seq)

<a id="source"></a>
### source

*Also:* source tree, source_envelope, source_prefix

1. *(EXTENSION-TREE)* Of a view tree: the tree whose bindings the view filters; reads and writes go through to it, and its events fire there. — **Home:** TREE §7.1. ***Definition owed.***

2. *(EXTENSION-TREE)* Of a merge: the snapshot whose bindings are applied, given as a hash in the content store or as an inline envelope from an extract. — **Home:** TREE §5.2.

*See also:* [view tree](#view-tree), [merge](#merge), [target](#target)

<a id="source-route"></a>
### source route

*Also:* route

*(EXTENSION-RELAY)* The path an originator dictates in a forward request's `route` field: the remaining relays in order, ending at the destination. Each relay pops the head and forwards to it, and each hop still needs that relay's `relay-forward` grant. — **Home:** RELAY §3.1.1.

*See also:* [next hop](#next-hop), [route table](#route-table), [ttl_hops](#ttlhops), [originator](#originator)

<a id="source-version-target-version"></a>
### source version / target version

*Also:* from version, to version, source

1. *(EXTENSION-REVISION)* In a version-transcription operation, the 'from' version (for a fast-forward or checkout the committed local head, for a three-way merge the common ancestor) and the 'to' version. A live path may be removed only if the source version's trie has it, the target's does not, and the target side deleted it with a deletion marker. — **Home:** REVISION §4.4.4.
   *Not to be confused with:* Not the 'source' of `source-wins`, which is the remote side of a merge.

2. *(EXTENSION-REVISION)* In cherry-pick, the version whose changes are applied, returned as `source` in the result. — **Home:** REVISION §4.5. ***Definition owed.***

*See also:* [version-transcription operation](#version-transcription-operation), [source-wins / target-wins](#source-wins-target-wins), [cherry-pick](#cherry-pick)

<a id="source-wins-target-wins"></a>
### source-wins / target-wins

*Also:* asymmetric merge strategy, asymmetric strategies, source-wins, symmetric strategies, target-wins

1. *(EXTENSION-REVISION)* `source-wins` takes the remote side's entity at a conflicting path and `target-wins` keeps the local side's. Which side is remote depends on merge order: only under `caller-perspective` is it the incoming version; under the default `deterministic` order it is the higher-hash version. — **Home:** REVISION §2.3.
   *Not to be confused with:* Not 'theirs' versus 'mine' under the default ordering. With `caller-perspective` the two strategies converge across peers only when one peer is authoritative.

2. *(EXTENSION-REVISION)* The two built-in asymmetric merge strategies: `source-wins` takes the remote side's entity at a conflicting path and `target-wins` keeps the local side's. Which side is remote depends on the merge order: only under `caller-perspective` is it the incoming version; under the default `deterministic` order it is the higher-hash version. — **Home:** REVISION §2.3.
   *Not to be confused with:* Not the 'source version' of a version-transcription operation.

*See also:* [caller-perspective](#caller-perspective), [deterministic](#deterministic)

<a id="special-form"></a>
### special form

*(EXTENSION-COMPUTE)* An expression whose operands are not all evaluated first. compute/if must be one: the branch not taken is never evaluated. — **Home:** COMPUTE §2.1.

*See also:* [short-circuit](#short-circuit)

<a id="spend"></a>
### spend

*(core)* To use a credential's or grant's authority to authorize a dispatch. Whether a dispatch is bound by a handler's grant is decided by whether it spends that grant or the peer's own root authority. — **Home:** core §1.4. ***Definition owed.***

*See also:* [dispatch](#dispatch), [credential](#credential)

<a id="split"></a>
### split

*Also:* split-request, system/group:split

*(EXTENSION-GROUP)* The group lifecycle operation that divides a group: new groups are formed for the distributed members, the original is dissolved, and the new groups must re-issue capabilities to contacts themselves. — **Home:** GROUP §6.5.

*See also:* [dissolve](#dissolve), [merge](#merge), [form](#form), [parent](#parent)

<a id="split-grants"></a>
### split grants

*(core)* A child capability may carry more grant entries than its parent, as long as each child grant is covered by some parent grant; no one-to-one match is needed. — **Home:** core §5.6.

*See also:* [attenuation](#attenuation), [delegation](#delegation), [grant](#grant)

<a id="split-peer"></a>
### split peer

*(EXTENSION-SIGNALING)* A peer whose parts run on two sides of an execution boundary, such as a browser main thread and a Worker. The bytes signed must equal the bytes produced and the bytes used must equal the bytes verified; nothing re-encodes them in the crossing. — **Home:** SIGNALING §6.5.

*See also:* [channel-identity binding](#channel-identity-binding), [entity fidelity](#entity-fidelity)

<a id="spreadsheet-semantic"></a>
### spreadsheet semantic

*(EXTENSION-COMPUTE)* Looking up a tree path or hash that holds a compute expression returns the expression's evaluated value, not the expression. A stored closure is a value and is returned as it is. — **Home:** COMPUTE §2.1.

*See also:* [value type](#value-type), [expression](#expression)

<a id="standard-compliance"></a>
### standard compliance

*(core)* The floor every peer meets: SHA-256 content hashing on the wire and Ed25519 verification, with `ecfv1-sha256` in its `hash_formats` and `ed25519` in its `key_types`. A floor peer's identity key is Ed25519. — **Home:** core §1.2a.
*Not to be confused with:* Not the home format: SHA-256 is recommended as home format, but a peer's home format may differ.

*See also:* [floor](#floor), [home format](#home-format), [key_type](#keytype)

<a id="standard-constraint"></a>
### standard constraint

*Also:* standard constraint types

*(EXTENSION-TYPE)* One of the eleven constraint types this extension defines at `system/type/constraint/{kind}` (min, max, min-length, max-length, min-count, max-count, pattern, one-of, not-one-of, format, type-pattern), evaluated by the standard constraint handler. — **Home:** TYPE §1.6.

*See also:* [custom constraint](#custom-constraint), [constraint handler](#constraint-handler), [convergence class](#convergence-class), [standard constraint handler](#standard-constraint-handler)

<a id="standard-constraint-handler"></a>
### standard constraint handler

*Also:* fixed evaluator

*(EXTENSION-TYPE)* The built-in handler registered at the prefix `system/type/constraint` that evaluates every standard constraint with fixed logic; it is deterministic, bounded and always terminates. — **Home:** TYPE §5.6.

*See also:* [standard constraint](#standard-constraint), [custom constraint](#custom-constraint), [constraint handler](#constraint-handler)

<a id="standing-capability"></a>
### standing capability

*(core)* A capability a principal armed for a handler to use later, such as an installation grant or a continuation's `dispatch_capability`. It can stand as the principal's capability in row 1; a propagated caller capability cannot. — **Home:** core §6.8. ***Definition owed.***
*Not to be confused with:* Not the caller capability passed along a dispatch chain.

*See also:* [row](#row), [arm](#arm), [principal](#principal)

<a id="standing-continuation"></a>
### standing continuation

*Also:* standing join

*(EXTENSION-CONTINUATION)* A continuation or join with no `remaining_executions` limit: it fires on every arriving result, never exhausts, and always advances under its stored `dispatch_capability` whoever reached it. — **Home:** CONTINUATION §3.1b.
*Not to be confused with:* Not a standing (long-lived) privilege, though its dispatch_capability is a standing capability.

*See also:* [remaining_executions](#remainingexecutions), [standing capability](#standing-capability), [completion policy](#completion-policy), [orphaned continuation](#orphaned-continuation), [fresh root](#fresh-root)

<a id="startup"></a>
### startup

*Also:* bootstrap (identity sense), startup ceremony

*(EXTENSION-IDENTITY)* The period from a peer's instantiation until its first `configure` that succeeds and issues at least one capability to a controller. The operations that set up initial state run then on the peer's own direct-store path, with no capability check. — **Home:** IDENTITY §6.0f.
*Not to be confused with:* Not the core's bootstrap types, though IDENTITY §12.5 calls the same period 'bootstrap'.

*See also:* [bootstrap](#bootstrap), [L0 / L1](#l0-l1)

<a id="startup-time-derivation"></a>
### startup-time derivation

*Also:* startup-time, runtime derivation, startup-time L0 access, recovery flow

*(EXTENSION-ROLE)* Issuing role-derived root capabilities during initial peer setup, before the role handler is registered, through the peer-owner's L0 direct store, with no caller capability and so no attenuation check against one. Runtime derivation is everything after, dispatched through `system/role:assign`; the L0 derivation entry point must be closed once the handler is registered, and the exclusion check still applies. — **Home:** ROLE §4.5.

*See also:* [L0 / L1](#l0-l1), [peer-owner](#peer-owner), [bootstrap](#bootstrap)

<a id="statement"></a>
### statement

*Also:* signed record a reader judges, signed statement, signer's statement

1. *(core)* A signer's statement: a signed entity counts as one only when its signature verifies and its type's specification entitles that signer. Presence in a tree or index does not make it one. — **Home:** core §3.5.

2. *(EXTENSION-IDENTITY)* In the identity extension: the signed record a reader judges, an identity attestation or a quorum's record about itself. An identity operation that creates one keeps its entitled signers' signatures as part of its effect. — **Home:** IDENTITY §6.2. ***Definition owed.***

3. *(EXTENSION-IDENTITY)* An identity attestation, or a quorum's record about itself. The text uses it for what an identity operation creates and signs, whose entitled signers' signatures must be kept. — **Home:** IDENTITY §6.2. ***Definition owed.***

*See also:* [attestation](#attestation), [reader](#reader), [verdict](#verdict), [signer](#signer), [keeper](#keeper)

<a id="static-literal"></a>
### static literal

*Also:* dynamic, static-literal

*(EXTENSION-COMPUTE)* Of a field in an expression: one whose referenced expression is a compute/literal, so its value is known without evaluating anything. Install audits static values (store paths, apply resources and capabilities); dynamic ones are checked when evaluation reaches them. — **Home:** COMPUTE §3.3. ***Definition owed.***

*See also:* [install](#install), [store (builtin)](#store-builtin), [audit log](#audit-log)

<a id="status"></a>
### status

*Also:* status code, Status column, status table, version status, system/revision/status, pending changes, merge result status, push result status

1. *(core)* The numeric, HTTP-style category of an EXECUTE_RESPONSE (200, 400, 403, ...); `result.data.code` names the specific error within it. The core's status table is the complete set. — **Home:** core §3.3.
   *Not to be confused with:* Not a transport's HTTP status: a binding's own HTTP status on its route is not an EXECUTE_RESPONSE status.

2. *(core)* The Status of a code in a registry table (content_hash_format, key_type): Production, Validated, Allocated (validation deferred), Reserved or Never allocated. It decides whether a peer may emit or must refuse the code; being able to encode a code is not permission to emit it. — **Home:** core §1.2.

3. *(EXTENSION-COMPUTE)* Of a compute subgraph: `active` (re-evaluated normally) or `frozen` (an error is at its result path and triggers are skipped until re-installation). — **Home:** COMPUTE §2.5.

4. *(EXTENSION-REVISION)* Of a versioned prefix: the `status` operation and its `system/revision/status` result, giving the current head, the known remote heads, the number of unresolved conflicts and the number of path changes since the last version. — **Home:** REVISION §2.5.
   *Not to be confused with:* Not a response status code.

5. *(EXTENSION-REVISION)* Of a revision operation's result: a string naming the outcome, for example `already_in_sync`, `fast_forward`, `merged`, `merged_with_conflicts`, `oscillation_detected` or `remote_empty` for merge and pull, and `up_to_date`, `pushed`, `behind`, `diverged` or `nothing_to_push` for push. — **Home:** REVISION §4.5. ***Definition owed.***

*See also:* [error code](#error-code), [EXECUTE_RESPONSE](#executeresponse), [seed](#seed), [reserved](#reserved), [status/body split](#status-body-split), [frozen](#frozen), [subgraph](#subgraph), [re-installation](#re-installation), [merge](#merge), [push](#push)

<a id="status-body-split"></a>
### status/body split

*(core)* A permission error during handler evaluation is a 200 response with an error body, while a request- or dispatch-level denial is a 4xx status. — **Home:** core §6.6.

*See also:* [status](#status)

<a id="stepindex"></a>
### step_index

*Also:* {step_index}

*(EXTENSION-CONTINUATION)* The coordinate in a chain-error marker path naming the failed step: the original request id of the dispatch at that step. There is no numeric step counter. — **Home:** CONTINUATION §3.4.
*Not to be confused with:* Not an integer position in the chain.

*See also:* [chain-error marker](#chain-error-marker), [sentinel](#sentinel)

<a id="stitch"></a>
### stitch

*Also:* determinism-critical stitch

*(EXTENSION-CONTINUATION)* The target a join fires to combine its slots into one output. A determinism-critical stitch needs every slot good and must reject a round with an error slot rather than produce output from it. — **Home:** CONTINUATION §3.5a. ***Definition owed.***

*See also:* [join](#join), [completion policy](#completion-policy), [slot](#slot)

<a id="storage-backend"></a>
### storage backend

*(core)* How a peer stores entities (memory, a database, files, or a mix). It is left to the implementation. — **Home:** core §1.10.

*See also:* [storage path](#storage-path), [content store](#content-store)

<a id="storage-path"></a>
### storage path

*(core)* A capability's storage path: the tree path where it is stored. It only locates the capability; revocation is decided by markers, so a missing or rebound path proves nothing. — **Home:** core §5.1.

*See also:* [revocation](#revocation), [content store](#content-store), [tree](#tree), [storage backend](#storage-backend), [canonical storage path](#canonical-storage-path)

<a id="store-builtin"></a>
### store (builtin)

*Also:* store, store builtin, system/compute/builtins/store

*(EXTENSION-COMPUTE)* The one compute builtin that writes: it evaluates its value expression and writes the result to a tree path. The write is authorized by the caller's capability, or by the installation grant when reactive, within the compute handler's serve bound, never by the handler's own grant; an error value is written as its code. — **Home:** COMPUTE §3.5.

*See also:* [override prohibition](#override-prohibition), [serve bound](#serve-bound)

<a id="store-and-bind"></a>
### Store and Bind

*Also:* Store step, Bind step, content-store event, tree-change event

*(core)* The two steps of a mutation on the emit pathway. Store writes the entity to the content store, firing a content-store event if the hash is new; Bind updates the tree binding at the target path, firing a tree-change event if it changes. — **Home:** core §6.10.

*See also:* [emit pathway](#emit-pathway), [content store](#content-store), [binding](#binding), [tree](#tree)

<a id="store-entry"></a>
### store-entry

*Also:* Mode S mailbox, Mode S mailbox entry, entry_hash_hex, inner_hash_hex, poll-request, poll-result, system/relay/store-entry

1. *(EXTENSION-RELAY)* A Mode S relay's mailbox entry, of type `system/relay/store-entry`, naming its namespace, expiry, placing peer and the inner envelope's hash. The relay binds it at `system/relay/store/{namespace}/{entry_hash_hex}` and the inner envelope at `.../inner/{inner_hash_hex}`; a receiver polls for entry hashes and fetches both with ordinary tree reads. — **Home:** RELAY §3.2. ***Definition owed.***
   *Not to be confused with:* Not a delivered request: an entry is content until a receiver passes its inner envelope to its own inbox's carried admission.

2. *(EXTENSION-RELAY)* A Mode S mailbox entry, `system/relay/store-entry`, naming its namespace, expiry, placing peer and the inner envelope's hash. The relay binds it at `system/relay/store/{namespace}/{entry_hash_hex}` and the inner envelope beside it; a receiver polls for entry hashes and fetches both with ordinary tree reads. — **Home:** RELAY §3.2. ***Definition owed.***

*See also:* [Mode S fallback](#mode-s-fallback), [inner envelope](#inner-envelope), [placement identity](#placement-identity), [namespace](#namespace)

<a id="store-first-rule"></a>
### store-first rule

*Also:* store-first resolution

*(EXTENSION-REGISTRY)* A configuration is read from its stored entity in the peer's tree and from nowhere else; a flag or other out-of-band setting only seeds that entity. So at load an operator's edit and a distribution's shipped value are the same bytes at the same path and cannot be told apart. — **Home:** REGISTRY §6a.9.2.

*See also:* [seed](#seed), [out-of-band](#out-of-band), [resolver-config](#resolver-config), [resolver ceiling](#resolver-ceiling)

<a id="store-safety"></a>
### store-safety

*(core)* The requirement that a peer's content store and tree index, including reference counts and shared per-entity metadata, stay correct when requests are dispatched concurrently. — **Home:** core §4.8.

*See also:* [content store](#content-store)

<a id="stored-authority"></a>
### stored authority

*(core)* Authority a peer keeps for its own later use, never presented by anyone. A capability minted at a caller's request and recorded with `minted_under` is an example: its grantee is the minting peer itself. — **Home:** core §6.2. ***Definition owed.***

*See also:* [minted_under](#mintedunder), [keep](#keep), [bearer credential](#bearer-credential)

<a id="strategy-rejection-contract"></a>
### strategy-rejection contract

*Also:* write-time strategy-rejection contract, write-time validation, read-time defensive validation, invalid_strategy

*(EXTENSION-REVISION)* The rule that invalid merge configuration is refused when written, with `400 invalid_strategy`, instead of being tolerated and quietly dropped when read: `lww` or `keep-both` as a `deletion_resolution`, or the `handler` sentinel without a handler path. The `merge-config` operation enforces it, as the only supported write path for merge configuration. — **Home:** REVISION §2.3.
*Not to be confused with:* Not read-time validation: a bad value read back from the tree can only be ignored, never refused, which is why the check sits at write time; a grant allowing direct `tree:put` on that namespace bypasses it and is a misconfiguration.

*See also:* [merge](#merge), [deletion_resolution](#deletionresolution), [handler-owned namespace](#handler-owned-namespace)

<a id="streaming-chunk-fetch"></a>
### streaming chunk fetch

*Also:* GET_BATCH_SIZE, streaming reassembly

*(EXTENSION-CONTENT)* For blobs over 64 MiB, the fetching side should request chunks in windows of `GET_BATCH_SIZE` hashes (recommended 16) and consume each batch before the next, writing the bytes straight to their destination, so its memory does not grow with the blob. — **Home:** CONTENT §7.1.

*See also:* [frame budget](#frame-budget), [reassembly](#reassembly), [sender / receiver (content transfer)](#sender-receiver-content-transfer)

<a id="strict"></a>
### strict

*(core)* A value must have the CBOR type its primitive type names; for example `primitive/bool` rejects 0 and 1, and integer types reject floats. — **Home:** core §2.4.

*See also:* [strict](#strict)

<a id="strict-mode"></a>
### strict mode

*(NTS)* A mode in which an implementation may reject entities that carry unknown fields. The text names it but does not define it. — **Home:** NTS §2.4. ***Definition owed.***

*See also:* [strict](#strict)

<a id="strict-verification"></a>
### strict verification

*(core)* Ed25519 verification as RFC 8032 §5.1.7 with an exact list of refusals, applied to every signature the protocol defines, so peers agree on which bytes verify. — **Home:** core §7.3.

*See also:* [strict](#strict)

<a id="structural-compatibility"></a>
### structural compatibility

*(NTS)* Two types are structurally compatible when their resolved definitions have the same fields with the same type references, so the same entity data is valid for both. Constraints do not count. — **Home:** NTS §12.2.

<a id="structural-enforcement"></a>
### structural enforcement

*(core)* Limiting a handler's tree access by giving it a view tree that contains only what its grants allow, instead of checking each access. — **Home:** core §6.7.

<a id="structural-layer"></a>
### structural layer

*(core)* The part of the tree's organization that follows from the primitives (prefix dispatch, multi-dimensional grants, self-descriptive metadata), as opposed to the naming layer, which is a design choice. — **Home:** core §1.9.

<a id="structural-root"></a>
### structural root

*(NTS)* The bare type `entity`, the shape `{type, data}` that every entity type specializes and from which content_hash is computed. — **Home:** NTS §2.7.1.

*See also:* [root](#root)

<a id="structural-sharing"></a>
### structural sharing

*(EXTENSION-TREE)* Reuse of unchanged trie nodes between versions of a tree: a change creates new nodes only along the changed key's path and refers to every other node by hash, so storage grows with changes, not with tree size. — **Home:** TREE App B.

*See also:* [trie](#trie), [snapshot](#snapshot), [dedup](#dedup)

<a id="structural-validation"></a>
### structural validation

*(core)* Checking an entity's fields against its declared type: field presence, field types and union matching. Done by Level 2 peers; value constraints are not part of it. — **Home:** core §2.11.

<a id="structure-step"></a>
### structure step

*(core)* The step of request verification, after the address gate and before the signature, that refuses `400 invalid_request` for a request breaking a shape rule, such as an unprotected request with no `expires_at`. — **Home:** core §5.2. ***Definition owed.***

*See also:* [scope](#scope), [unprotected request](#unprotected-request), [expires_at](#expiresat), [once](#once)

<a id="structured-primitive"></a>
### structured primitive

*(NTS)* A type that extends a primitive and also has fields; the primitive decides the encoding and the fields describe its internal structure. — **Home:** NTS §5.5.3.

<a id="structured-type"></a>
### structured type

*(NTS)* A type with fields and no primitive `extends` (or extending another structured type); encoded as a CBOR map. Most protocol types are structured types. — **Home:** NTS §5.5.1.

<a id="sub-context"></a>
### sub-context

*Also:* sub-contexts, parent context

1. *(EXTENSION-ROLE)* A context whose name contains a forward slash, such as `group/team-alpha`. It is still one context: the whole segment is one opaque string, with no nesting. — **Home:** ROLE §3.2.

2. *(EXTENSION-ROLE)* A context below a parent context (a department under an organization), for which exclusion from the parent might also be wanted. The extension defines no such relation. — **Home:** ROLE §8.5. ***Definition owed.***

*See also:* [context](#context), [exclusion](#exclusion)

<a id="sub-controller"></a>
### sub-controller

*Also:* sub-controller chain, sub-controller cert

*(EXTENSION-IDENTITY)* A controller whose cert is issued by another controller rather than the quorum: single-signed, always internal, and chained back to a top-level controller. It does not inherit `controller_grants`; capabilities issued to its own key govern what it may do. — **Home:** IDENTITY §4.2b.

*See also:* [controller](#controller), [top-level](#top-level), [resolve_controller_for_grants](#resolvecontrollerforgrants)

<a id="sub-dispatch"></a>
### sub-dispatch

*(core)* A dispatch one handler makes to another on the same peer, in-process. It is an ordinary EXECUTE through the same dispatch chain, and its result must be the same as for an external dispatch. — **Home:** core §3.3.

*See also:* [dispatch chain](#dispatch-chain), [EXECUTE](#execute)

<a id="sub-identity"></a>
### sub-identity

*Also:* delegated sub-identity

*(EXTENSION-CONTINUATION)* A non-peer actor holding grants delegated from a peer's root. It cannot install a continuation directly, since it is not in a chain the continuation handler can wield; it calls handler operations that create continuations under their own authority. — **Home:** CONTINUATION §1.1. ***Definition owed.***
*Not to be confused with:* Not a derived key or sub-account of an identity system.

*See also:* [writer check](#writer-check), [system-created continuation](#system-created-continuation)

<a id="subgraph"></a>
### subgraph

*Also:* installed subgraph, subgraph boundary, subgraph metadata, subgraph_id, subgraph_path, system/compute/subgraph

1. *(EXTENSION-COMPUTE)* The expression graph reachable from a root expression through hash references. An installation grant covers all of it, and the data, helpers and results under the root path travel with it. — **Home:** COMPUTE §3.3.
   *Not to be confused with:* Not any subset of a graph: it is everything reachable from one root.

2. *(EXTENSION-COMPUTE)* Its metadata entity at system/compute/processes/{subgraph_id}, recording the root path, the installation grant, the result path and the status. — **Home:** COMPUTE §2.5. ***Definition owed.***

*See also:* [root](#root), [install](#install), [installation grant](#installation-grant), [status](#status), [system/compute/processes](#system-compute-processes)

<a id="subgroup"></a>
### subgroup

*Also:* system/group/subgroup, subgroup entity, add_subgroup, remove_subgroup, subgroup graph hygiene, depth bound, mutual subgroup-side consent

*(EXTENSION-GROUP)* A group placed under another group by a subgroup entry that the parent's quorum signs; the subgroup keeps its own group entity and identity. The subgroup graph must have no cycles and no self-reference, and walks over it should stop at depth 32; the subgroup's consent is not required. — **Home:** GROUP §3.4.

*See also:* [parent](#parent), [hierarchical governance](#hierarchical-governance), [group](#group)

<a id="subject"></a>
### subject

*Also:* subject rule, glob_match subject

1. *(core)* The set of paths a handler acts on for a request. It must be drawn from the request's effective targets, and a handler must not widen it. — **Home:** core §5.4.
   *Not to be confused with:* Not an identity, as in a certificate subject or a token 'sub': here it is a set of paths.

2. *(EXTENSION-IDENTITY)* In a parent-managed identity: the person, such as a child, whose identity it is, who uses agents while parents hold the controller keys. — **Home:** IDENTITY §7.3. ***Definition owed.***
   *Not to be confused with:* Not the core's subject, the set of paths a handler acts on.

3. *(EXTENSION-REVISION)* Of `glob_match` in the revision extension: the string a pattern is tested against — the prefix-relative path for `exclude`, the entity type name for `exclude_types`, and the trie-relative path for a merge-configuration `pattern`. — **Home:** REVISION §2.4.
   *Not to be confused with:* Not the core subject, the set of paths a handler acts on for a request.

*See also:* [resource](#resource), [handler](#handler), [parent-managed](#parent-managed), [pattern](#pattern), [glob_match](#globmatch), [trie-relative path](#trie-relative-path)

<a id="subscribe"></a>
### subscribe

*Also:* subscribe EXECUTE, subscribe request, system/subscription:subscribe

*(EXTENSION-SUBSCRIPTION)* The operation that creates a subscription: an EXECUTE to `system/subscription` whose resource names the one pattern to watch and whose params give the delivery target and a deliver_token. The handler checks the token's chain, stores the subscription entity and returns its id; at capacity it returns a redirect. — **Home:** SUBSCRIPTION §3.1.
*Not to be confused with:* Holding subscribe does not grant reading the watched entities; that is get.

*See also:* [subscription](#subscription), [notification](#notification), [subscriber](#subscriber)

<a id="subscribee"></a>
### subscribee

*Also:* publisher, server, source peer

*(EXTENSION-SUBSCRIPTION)* The peer that owns the watched data, holds the subscription entity and delivers its notifications; its namespace authority issues the subscriber's caller capability. — **Home:** SUBSCRIPTION §1.2. ***Definition owed.***

*See also:* [subscriber](#subscriber), [subscription](#subscription)

<a id="subscriber"></a>
### subscriber

*Also:* `subscriber_identity`, identity that creates a subscription, subscriber_identity

*(EXTENSION-SUBSCRIPTION)* The identity that creates a subscription: the subscribe EXECUTE's author, stored as `subscriber_identity`. It must appear as a granter in the `deliver_token`'s chain, only it (or an administrator) may unsubscribe, and its notifications go to the `deliver_uri`, which need not be its own inbox. — **Home:** SUBSCRIPTION §3.1, §3.2. ***Definition owed.***

*See also:* [subscribe](#subscribe), [deliver_uri](#deliveruri)

<a id="subscriber-side-handler-restoration"></a>
### subscriber-side handler restoration

*Also:* subscriber process restart

*(EXTENSION-SUBSCRIPTION)* Re-registering inbox handlers for a subscriber's subscriptions after its process restarts. It is the application's job (typically an SDK helper at boot, or the network extension when installed); the substrate MUST NOT do it automatically. A transport reconnect needs none, since the subscription entities persist at the publisher. — **Home:** SUBSCRIPTION §5.7.

*See also:* [subscription](#subscription), [gap detection](#gap-detection)

<a id="subscription"></a>
### subscription

*Also:* subscription entity, system/subscription/{id}, subscription engine

*(EXTENSION-SUBSCRIPTION)* A standing request, stored as an entity at system/subscription/{id} on the watched peer, to deliver a notification to an inbox path on each matching change. The entity is the source of truth: it survives connection drops, and ends by unsubscribe, deliver-token expiry, its limits or server cleanup, each of which deletes it. — **Home:** SUBSCRIPTION §1, §2.1, §5.4.
*Not to be confused with:* Not a broker-held, connection-scoped registration: a durable tree entity, not connection state.

*See also:* [subscribe](#subscribe), [notification](#notification), [subscriber](#subscriber), [subscribee](#subscribee), [subscription limits](#subscription-limits), [renew](#renew)

<a id="subscription-limits"></a>
### subscription limits

*Also:* max_events, max_duration_ms, rate_limit, notification_budget, system/subscription/limits

*(EXTENSION-SUBSCRIPTION)* Optional bounds on one subscription: end after a number of notifications (max_events) or a lifetime (max_duration_ms), drop notifications above a per-minute rate (rate_limit), and the budget each notification's delivery gets (notification_budget). The server may tighten requested limits but not loosen them. — **Home:** SUBSCRIPTION §2.4, §4.6.

*See also:* [subscription](#subscription), [independent budget](#independent-budget), [completion contract](#completion-contract)

<a id="subscription-restoration"></a>
### subscription restoration

*Also:* restore-subscriptions, resubscribe, restore_subscriptions

*(EXTENSION-NETWORK)* After reconnection, re-activating delivery for subscriptions that survived in the tree: re-validating each deliver token, dropping subscriptions whose token expired, and re-registering subscriptions held on the remote peer. — **Home:** NETWORK §7.

*See also:* [session](#session), [subscription](#subscription)

<a id="subset-validation"></a>
### subset-validation

*Also:* subset bound

*(core)* How a capability request is judged: the caller asks for the exact narrower scope it wants, and the handler checks that the ask fits within the caller's capability and the matching policy entry. The request is the answer; no intersection is computed. — **Home:** core §6.2.
*Not to be confused with:* Not intersection: the handler never computes the overlap of two scopes.

*See also:* [request](#request), [scope](#scope), [policy entry](#policy-entry)

<a id="substitute-source"></a>
### substitute source

*Also:* substitute entry, system/substitute/source, substitute_type, source_peer_id, priority, substituter

*(EXTENSION-SUBSTITUTE)* A `system/substitute/source` entry naming another place a peer may fetch a given peer's content from: a type, an endpoint, a priority and an optional expiry. It is a claim of authority by the source peer, so it must carry that peer's signature; the bytes fetched through it need only match their hash. — **Home:** SUBSTITUTE §4.
*Not to be confused with:* Modelled on Nix substituters; not a cache or mirror the peer runs itself.

*See also:* [chain](#chain), [trust contract](#trust-contract), [convention](#convention), [configuring party](#configuring-party), [endpoint](#endpoint)

<a id="substrate"></a>
### substrate

*Also:* candidate.substrate, self-refreshing substrate, substrate-dependent, emulated dual-NAT, punch substrate

1. *(core)* What a conformant core peer is: a base that provides hooks (register, dispatch, emit, capability, connect) and does not limit what is built on top. — **Home:** core §9.

2. *(core)* The environment paths must fit in (file systems, URLs, database indexes), whose size limits are why long keys use a hash form in peer ids. — **Home:** core §1.5. ***Definition owed.***

3. *(EXTENSION-DISCOVERY)* Of an extension: a fixed interaction with pluggable backends, where each backend adds a way of doing the job without changing the interaction (discovery, network and registry are described this way). — **Home:** DISCOVERY §1. ***Definition owed.***
   *Not to be confused with:* Not the core peer as substrate (the core sense).

4. *(EXTENSION-IDENTITY)* A peer, as the thing identity assigns functions to: a keypair and its tree. — **Home:** IDENTITY §2.0.

5. *(EXTENSION-NETWORK)* In the network extension: the transport technology a connection or candidate runs on (tcp, quic, a WebRTC data channel), whose own behaviour can meet an obligation; for example a WebRTC data channel keeps its NAT mapping open by itself. — **Home:** NETWORK §10.3. ***Definition owed.***

6. *(EXTENSION-SIGNALING)* In the punch: the transport two peers punch over, tcp, quic or webrtc. Peers punch directly only over a substrate they share; otherwise they use a relay fallback, which is correct, not degraded. — **Home:** SIGNALING §7.3.1.

7. *(EXTENSION-SIGNALING)* In conformance claims: the test environment a result was obtained on, loopback, emulated dual-NAT or two real NATs. A claim must name it, and an emulated NAT counts only if it measures its own mapping and filtering. — **Home:** SIGNALING §11.5.1.
   *Not to be confused with:* Not a platform or runtime in general.

*See also:* [extensibility hook](#extensibility-hook), [home format](#home-format), [size-cutoff principle](#size-cutoff-principle), [attestation](#attestation), [substrate state](#substrate-state), [substrate primitive](#substrate-primitive), [quorum](#quorum), [peer graph](#peer-graph), [punched connection](#punched-connection), [candidate](#candidate)

<a id="substrate-primitive"></a>
### substrate primitive

*Also:* published algorithm reference, structured composition layer

1. *(core)* An extension that others build on, such as attestation and quorum. — **Home:** core §1.5a. ***Definition owed.***

2. *(EXTENSION-CONTENT)* A function offered directly on the content store to outside, SDK or third-party callers without a capability check. Content operations must not be exposed this way; reassembly is a published algorithm, and callers reach bytes through capability-checked handler operations. — **Home:** CONTENT §3.4. ***Definition owed.***
   *Not to be confused with:* Not the core sense, an extension others build on.

*See also:* [substrate](#substrate), [reassembly](#reassembly)

<a id="substrate-state"></a>
### substrate state

*(core)* What an implementation derives and persists, such as blobs, indexes and derived paths. It is authored under the peer's home format. — **Home:** core §1.2. ***Definition owed.***

*See also:* [substrate](#substrate)

<a id="subtree-hash-by-reconstruction"></a>
### subtree-hash by reconstruction

*(EXTENSION-TREE)* Getting a deterministic hash for any subset of bindings by building a fresh trie over just that subset; equal subsets give equal hashes on every peer that normalizes keys the same way. — **Home:** TREE §3.7.1.

*See also:* [math contract](#math-contract), [canonical-normalize](#canonical-normalize), [trie](#trie)

<a id="successor-candidate"></a>
### successor candidate

*Also:* head of the chain, observation record, supersedes

*(EXTENSION-DISCOVERY)* Because entities cannot change, a candidate whose peer-id becomes known after IDENTIFY is replaced by a new candidate carrying the peer-id and `supersedes` pointing at the first. The first stays as the observation record; decisions should reference the head of the chain, the newest one not superseded. — **Home:** DISCOVERY §2.2.

*See also:* [candidate](#candidate), [identity_hint](#identityhint)

<a id="suffix"></a>
### suffix

*(core)* The rest of a request's path after the dispatched handler's location; for example `/instances/backup` under a handler at `system/tree`. — **Home:** core §6.6.

*See also:* [pattern](#pattern), [handler](#handler)

<a id="suite"></a>
### suite

*(channel)* A named handshake configuration offered in the ecs exchange. There is one, `Noise_NNhfs_25519+MLKEM768_ChaChaPoly_SHA256`, which every peer must offer and support. — **Home:** ECS §2. ***Definition owed.***

*See also:* [retry](#retry), [channel binding](#channel-binding)

<a id="supersedeattestation"></a>
### supersede_attestation

*Also:* REBIND_KINDS

*(EXTENSION-IDENTITY)* The identity operation that replaces a live attestation with a successor that names it in `supersedes`. For an identity cert the successor may change `attesting` and `attested`, so a key can rotate; other kinds keep both. — **Home:** IDENTITY §6.0b.

*See also:* [rotation](#rotation), [supersedes chain](#supersedes-chain)

<a id="supersedes-chain"></a>
### supersedes chain

*Also:* supersedes, supersedes-chain, supersede, rebind, head

1. *(EXTENSION-REGISTRY)* The chain formed by each binding's `supersedes` field naming the binding it replaces. The tree pointer gives the live head; walking `supersedes` back from it reconstructs the history, so the chain is the audit log. Rebinding, transport updates and renewals extend it. — **Home:** REGISTRY §6.3, §3.

2. *(EXTENSION-REGISTRY)* Of a pending request: a new `register-request` for the same (target peer id, name) replaces the pending head. A new body is written and the pointer repoints; the old body stays in the store but can no longer be decided. — **Home:** REGISTRY §6a.9.3.

*See also:* [two-layer storage](#two-layer-storage), [revocation](#revocation), [pending-binding](#pending-binding), [renew-request](#renew-request)

<a id="supportedops"></a>
### supported_ops

*Also:* TREE_GET, CONTENT_GET, MANIFEST_GET

*(EXTENSION-NETWORK)* A transport profile field listing what the wire for that profile can carry, from the closed set EXECUTE, TREE_GET, CONTENT_GET and MANIFEST_GET. It describes the transport and grants nothing. — **Home:** NETWORK §6.5.1.
*Not to be confused with:* Not a capability: listing an operation authorizes nothing.

*See also:* [transport profile](#transport-profile), [three-prefix URL space](#three-prefix-url-space)

<a id="supporting-type"></a>
### supporting type

*(NTS)* A type the protocol defines that is not itself a protocol message, such as `system/peer`, `system/signature`, `system/handler` and `system/bounds`. A peer installs them under `system/type/*` at startup. — **Home:** NTS §11.2. ***Definition owed.***

*See also:* [type](#type), [bootstrap types](#bootstrap-types)

<a id="supportsrevocation"></a>
### supports_revocation

*(core)* A peer's declaration of whether it consults revocation markers. A peer with `supports_revocation = false`, or one that declares no revocation propagation bound, treats its observed set of revocations as empty. — **Home:** core §5.10. ***Definition owed.***

*See also:* [revocation](#revocation)

<a id="surface"></a>
### surface

*Also:* verb, two surfaces

*(EXTENSION-SIGNALING)* One of the two front ends offering the signaling verbs offer, collect and advertise: wrapped (entity dispatch) or unwrapped (the non-entity protocol). The verbs must be semantically identical on both; only error spellings and envelopes differ. — **Home:** SIGNALING §2.2.

*See also:* [wrapped surface](#wrapped-surface), [unwrapped surface](#unwrapped-surface), [core](#core)

<a id="suspect"></a>
### suspect

*Also:* suspect → disconnected, failure episode

*(EXTENSION-NETWORK)* The peer status between connected and disconnected, written when a failure episode opens (keepalive misses or a transport error). A peer still suspect when the grace period ends is written disconnected, keeping the reason that opened the episode. — **Home:** NETWORK §5.4a. ***Definition owed.***

*See also:* [system/peer/status](#system-peer-status), [reason](#reason), [miss (keepalive)](#miss-keepalive), [transport-error seam](#transport-error-seam)

<a id="suspended-continuation"></a>
### suspended continuation

*Also:* system/continuation/suspended, suspended process, suspended path, suspended_at

*(EXTENSION-CONTINUATION)* A saved request that could not complete (bounds ran out, a transient dispatch failure, or a handler chose to save it), stored under `system/continuation/suspended/` with enough state to rebuild it. It waits for `resume` or `abandon`. — **Home:** CONTINUATION §2.4.

*See also:* [resume](#resume), [abandon](#abandon), [suspension handler](#suspension-handler), [fresh root](#fresh-root)

<a id="suspension-handler"></a>
### suspension handler

*Also:* suspend()

*(EXTENSION-CONTINUATION)* An optional handler the dispatch layer registers; when a request runs out of TTL, budget or chain depth it saves the request as a suspended continuation and the 429 response carries its path. Without one, the request just fails. — **Home:** CONTINUATION §3.9.

*See also:* [suspended continuation](#suspended-continuation), [bounds](#bounds)

<a id="swap-discipline"></a>
### swap discipline

*(EXTENSION-REGISTRY)* The user's right to change what a distribution shipped: edit or reorder the resolver configuration, remove pinned registries, add chain entries, and replace shipped precedes with their own bindings. The distribution supplies defaults; the user owns the configuration. — **Home:** REGISTRY §7.2.

*See also:* [precede](#precede), [resolver-config](#resolver-config), [pin](#pin)

<a id="symmetric-nat"></a>
### symmetric NAT

*Also:* endpoint-independent mapping, NAT-type detection

*(EXTENSION-NETWORK)* A NAT that gives the same local socket a different mapping for each destination; a peer detects it when several reflectors report different observed addresses, and then should prefer a relay over a punch. — **Home:** NETWORK §6.7.1. ***Definition owed.***

*See also:* [NAT mapping](#nat-mapping), [reflector](#reflector), [prefer-relay memo](#prefer-relay-memo)

<a id="sync-merge"></a>
### sync merge

*Also:* going in

*(EXTENSION-REVISION)* Going in with no per-call value: the version `{root, parents: sorted(cover), derived: true}`, whose state at each path is decided by that path's own writes and the rule record in the state. It decides nothing, so peers holding the same writes mint one version, in any order and any topology. — **Home:** REVISION §3.6.

*See also:* [derived version](#derived-version), [cover](#cover), [frontier](#frontier)

<a id="sync-state-visibility"></a>
### sync-state visibility

*(EXTENSION-CONTENT)* Whether a peer expects missing content to arrive: it has an active subscription on the blob's namespace and a delivery path feeding its content store. With it, absent content is reported as pending (503); without it, as not found (404). How it is determined is up to the implementation. — **Home:** CONTENT §3.4.

*See also:* [partial-sync condition](#partial-sync-condition)

<a id="synchronization"></a>
### synchronization

*Also:* sync

*(core)* Updating a peer's cached copy of another peer's data, which it holds under that peer's id; subscriptions keep the copy current. — **Home:** core §1.4. ***Definition owed.***

*See also:* [local view](#local-view), [subscription](#subscription)

<a id="synchronized-desynchronized-stream"></a>
### synchronized / desynchronized (stream)

*Also:* synchronized, SYNCHRONIZED, DESYNCHRONIZED

*(core)* Whether a received byte stream is still aligned on a frame boundary after a refusal. If the length prefix completed, the stream is synchronized and the session may continue; a truncated frame or a length prefix that never completes leaves it desynchronized, and the session must end. — **Home:** core §4.11.

*See also:* [frame](#frame), [pre-admission refusal](#pre-admission-refusal)

<a id="synchronous"></a>
### synchronous

*Also:* synchronous consumer, Phase 1, asynchronous notification, Phase 2

1. *(SYSTEM-COMPOSITION)* Of an emit-pathway consumer: it runs inside the write's own sequence. Synchronous (Phase 1) consumers fire in priority order, each runs to completion before the next starts, and their own writes cascade inside that sequence. The write settles when the last one finishes, and the operation returns after that. Asynchronous (Phase 2) delivery happens after the write settles, unordered against the caller's return. The word is about order, not time. — **Home:** SYSTEM-COMPOSITION §1.3; SDK-OPERATIONS §3.2. ***Definition owed.***
   *Not to be confused with:* Not a call that must return without waiting. A step may take as long as its storage takes, and the order is the same.

2. *(SDK-OPERATIONS)* Of Level 0 store access: a direct read or write of the content store and location index, without handler dispatch. The text says *"synchronous read/write"* in the programming-language sense, a call that returns its result. — **Home:** SDK-OPERATIONS §2.7. ***Definition owed.***
   *Not to be confused with:* Not sense 1. That a call returns its result does not mean the store answers without waiting, or answers from memory.

*See also:* [settled state](#settled-state), [emit pathway](#emit-pathway), [cascade](#cascade), [synchronous consistency](#synchronous-consistency)

<a id="synchronous-consistency"></a>
### synchronous consistency

*(EXTENSION-QUERY)* The requirement that indexes agree with the tree: once a tree write returns successfully, every later query reflects it. — **Home:** QUERY §3.3.

*See also:* [secondary index](#secondary-index)

<a id="system-content-handler"></a>
### system content handler

*Also:* system/content, system content transfer

*(EXTENSION-CONTENT)* The optional handler at `system/content/` that reads and writes the content store by hash, for any entity type, through `get` and `ingest`. It lists nothing and does no ownership check, so it is gated only by capability, namespace and knowledge of the hash; ordinary content access goes through the owning handler instead. — **Home:** CONTENT §6.

*See also:* [system/content:get](#system-content-get), [system/content:ingest](#system-content-ingest), [namespace](#namespace), [handler-centric access model](#handler-centric-access-model), [namespace-scoped topology](#namespace-scoped-topology)

<a id="system-extension"></a>
### system extension

*(core)* An extension whose handlers live under `system/*` and register through the handlers handler after initialization (capability, compute, content, inbox, continuation, subscription), unlike domain handlers. — **Home:** core §6.9. ***Definition owed.***

<a id="system-handler"></a>
### system handler

*(core)* A handler at a `system/*` path, such as the tree, handlers, types, capability and connection handlers. It has no authority beyond its grant. — **Home:** core §6.2.
*Not to be confused with:* Not privileged: no handler, system or not, has authority beyond its grants.

<a id="system-created-continuation"></a>
### system-created continuation

*(EXTENSION-CONTINUATION)* A continuation a handler installs on behalf of a caller (for example for inbox delivery), under its own grant, with a `dispatch_capability` attenuated from that grant. The writer check passes because the handler is in the chain. — **Home:** CONTINUATION §3.2.

*See also:* [caller-created continuation](#caller-created-continuation), [install](#install), [writer check](#writer-check), [system handler](#system-handler)

<a id="system-capability-network-dialback"></a>
### system/capability/network-dialback

*Also:* network-dialback

*(EXTENSION-NETWORK)* The capability that gates check-reachability. A peer should grant it only to peers it is actively connecting with, and must rate-limit dial-backs per requester, because a dial-back makes the responder send traffic to an address. — **Home:** NETWORK §6.7.4.

*See also:* [dial-back](#dial-back), [system/capability/network-reflect](#system-capability-network-reflect)

<a id="system-capability-network-reflect"></a>
### system/capability/network-reflect

*Also:* network-reflect

*(EXTENSION-NETWORK)* The capability that gates observe-address, separate from the admin grant for the network handler. A broad default grant is reasonable because the answer only tells the requester about itself, but serving is still rate-limited. — **Home:** NETWORK §6.7.4.

*See also:* [observe-address](#observe-address), [system/capability/network-dialback](#system-capability-network-dialback)

<a id="system-compute-constraint"></a>
### system/compute constraint

*Also:* max_compute_operations, max_compute_depth, constraint_keys

*(EXTENSION-COMPUTE)* The entry under the key `system/compute` in a capability's constraints, which can set max_compute_operations and max_compute_depth. Each missing field falls back to the peer default; delegation keeps the value unchanged; an unknown field makes the grant entry unreadable for compute. — **Home:** COMPUTE §5.5.

*See also:* [constraint](#constraint), [budget](#budget), [unreadable](#unreadable)

<a id="system-compute-processes"></a>
### system/compute/processes

*Also:* system/compute/processes/*

*(EXTENSION-COMPUTE)* The tree prefix where the compute handler keeps installed-subgraph metadata, written under its own grant. It is scanned on restart to rebuild the dependency index. — **Home:** COMPUTE §3.3.
*Not to be confused with:* Not operating-system processes.

*See also:* [subgraph](#subgraph), [managed namespace](#managed-namespace), [install](#install)

<a id="system-content-descriptor-entity"></a>
### `system/content/descriptor` entity

*Also:* consumption format, descriptor, descriptor path convention, descriptors_for, presence rule, publisher, system/content/descriptor

*(EXTENSION-CONTENT)* One publisher's declaration that a blob can be consumed in a given format (a media type and/or a type reference), bound at `/{publisher}/system/content/descriptor/{B_hex}/{D_hex}`. Anyone may publish any number per blob; a consumer must reject one whose `content` field is not the blob in its path, and chooses by its own policy which to honor. — **Home:** CONTENT §2.4.
*Not to be confused with:* Not metadata on the blob and not an authoritative label: the blob is unchanged, and a descriptor proves nothing about what the blob is.

<a id="system-content-get-request"></a>
### `system/content/get-request`

*(EXTENSION-CONTENT)* The input type of the system content handler's `get`, a list of hashes. — **Home:** CONTENT §6.2. ***Definition owed.***

*See also:* [get-request](#get-request)

<a id="system-content-get"></a>
### system/content:get

*Also:* content-response, found / missing, wire shape contract

*(EXTENSION-CONTENT)* Retrieval by hash from the content store: given a list of hashes, the response lists `found` and `missing` hashes, and the found entities travel in the envelope's `included` map. The request must name the namespace path as its resource. Unlike the tree handler's `get`, it addresses by hash, not path. — **Home:** CONTENT §6.2.
*Not to be confused with:* Not the tree handler's path-addressed `get`.

*See also:* [system content handler](#system-content-handler), [frame budget](#frame-budget), [namespace](#namespace), [path-as-resource convention](#path-as-resource-convention)

<a id="system-content-ingest"></a>
### system/content:ingest

*Also:* envelope mode, entity mode, result root pass-through

*(EXTENSION-CONTENT)* Writing entities into the content store, given either an envelope (its root and every included entity, each checked against its key) or one entity. It returns the root hash and a count, and the root itself in envelope mode. It is idempotent and fires no subscriptions; in the namespace-scoped topology it also binds each hash under the namespace. — **Home:** CONTENT §6.3.
*Not to be confused with:* The content extension's handler-operations table describes `ingest` as chunking bytes and returning the blob hash, which does not match this definition.

*See also:* [system/content:get](#system-content-get), [system content handler](#system-content-handler), [Hash Tree Presence](#hash-tree-presence), [content store](#content-store)

<a id="system-envelope"></a>
### `system/envelope`

*(core)* The envelope structure used as a general entity bundle — by extract, ingest and handler results that package several entities — with no protocol meaning of its own. — **Home:** core §3.1.1. ***Definition owed.***

*See also:* [envelope](#envelope)

<a id="system-hash"></a>
### `system/hash`

*Also:* hash type

*(core)* The type of every content hash: a byte string whose leading bytes are a varint format code and whose remaining bytes are the raw digest. — **Home:** core §2.5.
*Not to be confused with:* Not a hex or text string: on the wire it is raw bytes, with the format code as part of the value.

*See also:* [content hash](#content-hash), [varint](#varint), [zero hash](#zero-hash)

<a id="system-identity"></a>
### `system/identity/`

*Also:* system/identity

*(EXTENSION-IDENTITY)* The closed namespace the identity extension owns, laid out by audience tier: `internal/`, `public/`, `relationships/{contact}/`, plus `contacts/`, `events/` and `peer-config`. The tier a record sits in decides what syncs to whom. It is also the handler's path. — **Home:** IDENTITY §5.1.

*See also:* [audience](#audience), [mode](#mode), [two-tier sync](#two-tier-sync), [three-tier sync](#three-tier-sync)

<a id="system-peer"></a>
### `system/peer`

*Also:* identity entity, peer entity

*(core)* The entity type that represents a peer's identity: its data is the public key and key type, so its content hash depends on the key alone. The peer ID is not a field of it. — **Home:** core §3.13.
*Not to be confused with:* Not a peer record or connection; and not the `system/peer/...` tree subtree or the `system/peer-id` string type, which share the name (core §3.13 lists all three).

*See also:* [system/peer-id](#system-peer-id), [signature](#signature)

<a id="system-peer-id"></a>
### `system/peer-id`

*Also:* peer ID type

*(core)* The string type of a peer ID: the Base58 encoding of key type, hash type and digest. Used wherever a peer ID is carried, including as the first segment of an absolute path. — **Home:** core §2.8.
*Not to be confused with:* Not the `system/peer` entity: that is the key-bearing entity; this is the printable identifier derived from it.

*See also:* [system/peer](#system-peer)

<a id="system-peer-status"></a>
### `system/peer/status`

*Also:* peer status, status enum

*(EXTENSION-NETWORK)* The peer lifecycle entity — connected, suspect or disconnected, plus a reason — that lifecycle consumers subscribe to; it is this peer's own view of the remote. It is written only on a change of status or reason, never per keepalive tick. — **Home:** NETWORK §5.4.1.

*See also:* [transition-written](#transition-written), [suspect](#suspect), [reason](#reason), [per-peer set](#per-peer-set)

<a id="system-protocol-connect"></a>
### `system/protocol/connect`

*Also:* connection handler, connect handler

*(core)* The connection handler's path: the one path whose location the protocol fixes. Its operations are the session's own and run without an author or capability. — **Home:** core §1.9.
*Not to be confused with:* Not a TCP connect or a URL endpoint: it is a handler path inside the peer's tree.

*See also:* [hello](#hello), [session](#session), [pre-authorization](#pre-authorization)

<a id="system-query-count"></a>
### `system/query:count`

*Also:* count

*(EXTENSION-QUERY)* The exact number of entities matching a query expression, after capability filtering; paging and ordering fields are ignored. — **Home:** QUERY §5.3.

*See also:* [query expression](#query-expression)

<a id="system-query-find"></a>
### `system/query:find`

*Also:* find

*(EXTENSION-QUERY)* Evaluate a query expression against the indexes and return the matching entities the caller may see, as a page of matches (path, hash, type) with `total`, `has_more` and a cursor. — **Home:** QUERY §5.2.

*See also:* [query expression](#query-expression), [cursor](#cursor)

<a id="system-quorum"></a>
### `system/quorum`

*Also:* `system/quorum` entity

*(EXTENSION-QUORUM)* A list of signers and a threshold K, with no keypair of its own. It acts only through K of its N constituents signing other entities. In the identity extension it is the root of authority an identity's certs chain back to. — **Home:** QUORUM §2.
*Not to be confused with:* Not a quorum in the consensus-protocol sense (a majority of replicas): it is a fixed signer roster and threshold.

*See also:* [quorum](#quorum)

<a id="system-resource-limits"></a>
### `system/resource-limits`

*Also:* resource limits, resource_limits

*(NTS)* The type of a grant's optional `resource_limits`: constraints on resource consumption for capability tokens. — **Home:** NTS §10.8. ***Definition owed.***

*See also:* [resource](#resource)

<a id="system-revision"></a>
### `system/revision/`

*Also:* system/revision, revision namespace, system/revision/{H}/

*(EXTENSION-REVISION)* The namespace the revision extension owns and closes. Each prefix's state is under `system/revision/{H}/` (head, active branch, branches, tags, conflicts, remotes, config) and global merge configuration is under `system/revision/config/merge/`; version entries themselves sit in the content store, not at tree paths. — **Home:** REVISION §3.1.1. ***Definition owed.***
*Not to be confused with:* The handler at the same path is named `version` in its manifest.

*See also:* [prefix](#prefix), [revision (extension)](#revision-extension)

<a id="system-role-delegate"></a>
### `system/role:delegate`

*Also:* delegate (role operation)

*(EXTENSION-ROLE)* The role operation by which a peer holding a role lets another peer act in it within the same context, while keeping its own assignment. The delegation capability is signed by the delegator, has the delegator's role-derived capability as its parent, and is stored on the role-derived path so exclusion and revocation reach it. — **Home:** ROLE §5.6.
*Not to be confused with:* Not the capability handler's `delegate`, and not required for re-attenuating a role-derived capability: that is plain core delegation.

*See also:* *member-to-member delegation*

<a id="system-role-re-derive"></a>
### `system/role:re-derive`

*Also:* re-derive (role operation)

*(EXTENSION-ROLE)* The role operation that re-issues the role-derived capabilities of every assignee of a role in a context, issuing each new one before revoking the old. An assignee whose new grants the caller cannot cover keeps the old capability and the cascade continues; requests still using a revoked one fail `403 capability_revoked`. — **Home:** ROLE §5.5.

*See also:* *re-derive*

<a id="system-signature"></a>
### `system/signature`

*Also:* `system/signature` entity, signature entity

*(core)* The entity type of a signature: it names the content hash it signs (`target`), the signer's identity entity (`signer`) and the signature bytes. Signatures point to what they sign; the signed entity does not reference them. — **Home:** core §3.5.
*Not to be confused with:* Not a field inside the signed message: it is a separate entity carried beside it, found by target-matching.

*See also:* [target-matching](#target-matching), [signature](#signature), [verifier](#verifier)

<a id="system-tree"></a>
### `system/tree`

1. *(EXTENSION-TREE)* The path of the core tree handler, to which the tree extension adds its operations; every tree operation targets it. — **Home:** TREE §9.

2. *(EXTENSION-TREE)* The namespace subtree `system/tree/`, closed and owned by the tree extension, holding its types and its stored state. — **Home:** TREE header. ***Definition owed.***

*See also:* [tree handler](#tree-handler), [base permission](#base-permission)

<a id="system-tree-path"></a>
### `system/tree/path`

*Also:* path type

*(core)* The string type of a tree path: a location in the entity tree, used for handler routing, capability scopes and pattern matching. — **Home:** core §2.6.

*See also:* [path](#path), [tree](#tree)

<a id="system-type-name"></a>
### `system/type/name`

*Also:* type name type

*(core)* The string type of a type name, such as `system/protocol/execute` or `primitive/string`. The name, not where the definition is stored, is what peers agree on. — **Home:** core §2.7.
*Not to be confused with:* Not a tree path, though by convention a definition is stored at `system/type/{type_name}`.

*See also:* [type](#type)

<a id="t-section"></a>
## T

<a id="tag"></a>
### tag

*Also:* tags, tag pointer, tag (operation)

1. *(EXTENSION-REVISION)* An immutable named pointer to a version of a prefix, stored at `system/revision/{H}/tags/{name}`. Creating a tag that already exists fails; a tag can be deleted, and the version it names is kept from garbage collection. — **Home:** REVISION §4.4.13.
   *Not to be confused with:* Not an annotated git tag: it holds only a version hash, no message or signature.

2. *(EXTENSION-SIGNALING)* The rendezvous key mode whose input is a byte-exact public label, so anyone who knows the label meets. A discovery convenience, not access control. — **Home:** SIGNALING §3.2.

*See also:* [branch](#branch), [head](#head), [mode](#mode), [secret](#secret), [byte-exact](#byte-exact)

<a id="tail-call"></a>
### tail call

*Also:* tail position, trampoline

*(EXTENSION-COMPUTE)* Evaluation of an expression in tail position — a closure body, an if branch, a let body, or an expression reached by a lookup — by reusing the current depth frame. Tail calls consume no depth but still use budget, and every engine must behave the same way. — **Home:** COMPUTE §10.1.
*Not to be confused with:* The value the evaluator returns for a tail call is internal, and is not an EXTENSION-CONTINUATION continuation.

*See also:* [budget](#budget), [depth](#depth)

<a id="target"></a>
### target

*Also:* target_tree, target_prefix

1. *(core)* In a signature: the content hash of the entity the signature signs. — **Home:** core §3.5.

2. *(core)* In a request: the paths an operation accesses, listed in `resource.targets` (with optional `exclude`). This is the authorization target, separate from the URI that routes to a handler. — **Home:** core §3.2.
   *Not to be confused with:* Not the URI: the URI selects the handler; the targets are what capability path scopes are checked against.

3. *(EXTENSION-TREE)* Of a diff: the second snapshot, compared against the base. — **Home:** TREE §4.1. ***Definition owed.***

4. *(EXTENSION-TREE)* Of a merge: the tree the bindings are written into, the default tree unless `target_tree` names another. — **Home:** TREE §5. ***Definition owed.***

*See also:* [target-matching](#target-matching), [resource](#resource), [URI](#uri), [target handler](#target-handler), [diff](#diff), [merge](#merge), [source](#source)

<a id="target-handler"></a>
### target handler

*(core)* The handler whose declared constraint keys decide whether a grant entry is readable — the dispatched handler, the tree handler, or the sub-dispatched handler, depending on the check. — **Home:** core §5.6.

*See also:* [target](#target)

<a id="target-matching"></a>
### target-matching

*Also:* target matching

*(core)* Finding a detached signature by scanning an envelope's `included` map for a `system/signature` whose `target` equals the signed entity's content hash, and, for a capability, whose `signer` is the capability's `granter`. Requests must be verified this way. — **Home:** core §3.2, §3.6. ***Definition owed.***
*Not to be confused with:* Not the invariant pointer path a persisted signature may be stored at.

*See also:* [system/signature](#system-signature), [included](#included), [verifier](#verifier)

<a id="targetcert"></a>
### `target_cert`

*Also:* lookup_target_cert

*(EXTENSION-IDENTITY)* The field of a lifecycle event naming the cert it rotates, recovers or retires. The issuer must carry that cert with the event; a reader that cannot find it does not apply the event. — **Home:** IDENTITY §3.3.

*See also:* [rotation](#rotation), [identity-retirement](#identity-retirement), [lifecycle event](#lifecycle-event)

<a id="targetpeerid"></a>
### `target_peer_id`

*(EXTENSION-REGISTRY)* The peer id a binding's name resolves to, written as the Base58 peer-id string. It is an identity, not a content hash; a self-certifying name equals it, and the ownership proof of a registration is a signature by it. — **Home:** REGISTRY §3.
*Not to be confused with:* Not the content hash of a peer entity.

*See also:* [self-certifying](#self-certifying), [ownership proof](#ownership-proof), [peer id](#peer-id)

<a id="template-variable"></a>
### template variable

*Also:* template variables, template resolution, resolve_templates, {context}, {peer_id}

*(EXTENSION-ROLE)* A `{context}` or `{peer_id}` placeholder in the handler and resource paths of a role definition's grants. It is replaced by plain text substitution when a grant is issued, not when the role is defined; `{peer_id}` becomes the assignee's `{peer_id_hex}`, never a Base58 peer ID. — **Home:** ROLE §2.1.

*See also:* [role](#role), [grant derivation](#grant-derivation), [{peer_id_hex}](#peeridhex)

<a id="temporal-validity"></a>
### temporal validity

*(EXTENSION-IDENTITY)* The check that the current time lies between an attestation's `not_before` and `expires_at`, made on every attestation `process_attestation` handles. An expired attestation is not live; a future-dated one is rejected. — **Home:** IDENTITY §9.3.

*See also:* [live](#live)

<a id="terminal-hop"></a>
### terminal hop

*Also:* intermediate hop, relay-authored inbox delivery

*(EXTENSION-RELAY)* The hop at which the next hop is the destination itself. There the relay delivers the inner envelope's bytes, unopened, as content of a `system/inbox:receive` it authors to the destination's declared inbox path; any other hop is an intermediate hop, which forwards. — **Home:** RELAY §3.1.1.
*Not to be confused with:* Not a delivery of the originator's request on the relay's session: the destination runs it by carried admission, on the originator's own signature.

*See also:* [next hop](#next-hop), [hop](#hop), [inner envelope](#inner-envelope), [carried admission](#carried-admission), [inbox-relay declaration](#inbox-relay-declaration)

<a id="third-party-delivery"></a>
### third-party delivery

*Also:* delegating leaf, delegation authority

*(EXTENSION-SUBSCRIPTION)* A subscription whose deliver_uri is a third peer's inbox: the watched peer delivers there directly. The deliver_token must root at the receiving peer with the subscriber in its chain, so the subscriber needs delegation authority from that peer. — **Home:** SUBSCRIPTION §6.1, §6.2.

*See also:* [in-chain granters](#in-chain-granters), [same-peer delivery](#same-peer-delivery)

<a id="three-layers-of-type-validation"></a>
### three layers of type validation

*Also:* Layer 1, Layer 2, Layer 3

*(EXTENSION-TYPE)* The order in which an entity is checked against its type: structural validation (core, no dispatch), then standard constraints, then custom constraints, each constraint dispatched to a handler like any other request. — **Home:** TYPE §2.1.

*See also:* [structural validation](#structural-validation), [standard constraint](#standard-constraint), [custom constraint](#custom-constraint)

<a id="three-parallel-mechanisms"></a>
### three parallel mechanisms

*Also:* cap-chain machinery, entity-level validation, three-parallel-mechanisms invariant, two parallel mechanisms, two-mechanisms invariant, verify_attestation, verify_k_of_n_signatures

1. *(EXTENSION-GROUP)* The rule that capability chains and identity or group attestations stay separate: group attestations are checked only at the entity level by the attestation and quorum verifiers, capability-chain verification never processes them, and the group's quorum and controller key never sign capabilities — the group's agent keypair does. — **Home:** GROUP §3.7.

2. *(EXTENSION-IDENTITY)* The rule that capabilities, attestations and quorums are three distinct entity classes, each checked by its own validator. An attestation or quorum is never verified as a capability chain. — **Home:** IDENTITY §2.2.

*See also:* [attestation](#attestation), [quorum](#quorum), [capability](#capability), [agent](#agent)

<a id="three-slots"></a>
### three slots

*Also:* cross-peer capability provenance, three slots (capability provenance)

*(core)* A capability used in a request has three identities, checked at different points: the root (the owner of the resource acted on), the grantee of the leaf (the request's author, the wielder), and the in-chain granters (every party that attenuated it). In a same-peer case all three are one identity. — **Home:** core §5.2.

*See also:* [wielder](#wielder), [grantee](#grantee), [granter](#granter), [cross-peer](#cross-peer)

<a id="three-key-default"></a>
### three-key default

*Also:* 3-key default

1. *(EXTENSION-IDENTITY)* The recommended identity configuration: a K-of-N quorum, one controller and an agent per device, giving recovery, multi-device use and stable recognition by contacts. The controller also serves as the identifier, so its key is the handle contacts cache. — **Home:** IDENTITY §11.3, §2.3.
   *Not to be confused with:* Not the four-key advanced shape, where a separate identifier peer holds the handle.

2. *(EXTENSION-IDENTITY)* A K-of-N quorum, one controller and an agent per device. The controller's key is also the handle contacts cache. 'Three keys' counts the quorum as one. — **Home:** IDENTITY §11.3.

*See also:* [four-key advanced](#four-key-advanced), [shape](#shape), [handle](#handle)

<a id="three-layer-exclusion-model"></a>
### three-layer exclusion model

*Also:* layer 1, layer 2, layer 3, block new derivation, TOCTOU race, leak, unswept, dispatch-level exclusion checking

*(EXTENSION-ROLE)* Exclusion is enforced in three layers: layer 1 revokes the excluded peer's role-derived capabilities by marker; layer 2 stops any derivation path minting a new one; layer 3, optional, lets context-aware handlers refuse the peer outright. The layer-2 check must be atomic with the mint so no unrevoked capability (a leak) survives an exclusion. — **Home:** ROLE §6.1.

*See also:* [exclusion](#exclusion), [is_excluded](#isexcluded), [fleet-wide reactive sweep](#fleet-wide-reactive-sweep), [revocation marker](#revocation-marker)

<a id="three-prefix-url-space"></a>
### three-prefix URL space

*Also:* tree_url_prefix, content_url_prefix, manifest_url_prefix, tree_leaf_suffix, tree_listing_suffix, append-one / strip-one, content_layout

*(EXTENSION-NETWORK)* The three URL prefixes an http-poll profile carries: tree_url_prefix for path-keyed reads (with tree_leaf_suffix for an entry and tree_listing_suffix for a listing), content_url_prefix for hash-keyed bytes, and manifest_url_prefix for the one signed root. They may share one origin or sit on separate ones. — **Home:** NETWORK §6.5.3.

*See also:* [signed_pointer](#signedpointer), [route demux](#route-demux)

<a id="three-tier-sync"></a>
### three-tier sync

*(EXTENSION-IDENTITY)* How a per-relationship subtree reaches its one named contact: a two-way subscription between the identity and that contact. What the three tiers are is not stated. — **Home:** IDENTITY §5.2. ***Definition owed.***

*See also:* [two-tier sync](#two-tier-sync), [mode](#mode), [audience](#audience)

<a id="three-way"></a>
### three-way

*Also:* default merge strategy, default three-way, diff3, three-way merge

1. *(EXTENSION-REVISION)* The built-in merge strategy that diffs both sides against their common ancestor, merges changes that do not overlap and records a conflict where they do. It is the default strategy. — **Home:** REVISION §2.3. ***Definition owed.***
   *Not to be confused with:* Not `field-level`: that is the name of the algorithm the merge runs, not a strategy an operator may select.

2. *(EXTENSION-REVISION)* Compare each conflicting entity's data with the common ancestor's field by field and take whichever side changed each field. It fails, leaving a conflict entity, when both sides changed a field differently, when one side deleted the path, or when the ancestor has no entity there. — **Home:** REVISION §2.3.
   *Not to be confused with:* Not a line-based text diff3: the built-in works on an entity's data fields; merging text needs a custom merge handler.

*See also:* [merge](#merge), [common ancestor](#common-ancestor), [custom merge handler](#custom-merge-handler)

<a id="tier"></a>
### tier

*Also:* Tier 0, tree-scoped resolution, content store access model, validate_compute_resolvable

1. *(EXTENSION-COMPUTE)* Of hash resolution: one of three ways a hash in an expression may be resolved — from the request envelope's included map, through tree paths the capability covers (the default), or directly from the content store under the content_store_access allowance. — **Home:** COMPUTE §4.2.

2. *(EXTENSION-COMPUTE)* Tier 0, 1, 2: the checks a resolved entity must pass to be returned — the content_store_access allowance, being a compute type, or being in the installed subgraph's sealed set of authorized hashes. Otherwise it is not resolvable, so compute cannot read arbitrary content. — **Home:** COMPUTE §4.2. ***Definition owed.***

*See also:* [reverse index](#reverse-index), [encountered-during-read](#encountered-during-read), [path hint](#path-hint), [allowances](#allowances)

<a id="timestamp"></a>
### timestamp

*Also:* cross-cutting timestamp convention, timestamp convention, wall-clock milliseconds

*(core)* Every expiry, revocation and creation timestamp in capability types is wall-clock milliseconds since the Unix epoch, set by the handler from its own clock when the entity is built; caller-supplied `created_at` and `revoked_at` are ignored. — **Home:** core §6.2.
*Not to be confused with:* Not seconds, and not a logical clock.

*See also:* [validity](#validity), [ttl](#ttl), [MIN_DEFINED](#mindefined), [expires_at](#expiresat), [skew](#skew)

<a id="timestamp-capture-discipline"></a>
### timestamp-capture discipline

*Also:* redelivery vs re-occurrence

*(EXTENSION-CONTINUATION)* A chain-error marker's `timestamp` is taken when the failure happens, not when the marker is bound, so a redelivered report of the same failure produces the same bytes and the same path, while a real repeat produces a new marker. — **Home:** CONTINUATION §3.10.6.

*See also:* [per-occurrence addressing](#per-occurrence-addressing), [chain-error marker](#chain-error-marker)

<a id="token-lifetime"></a>
### token lifetime

*Also:* role.ttl, issuing handler's own grant, vacuous bound

*(EXTENSION-ROLE)* The expiry of a role-derived capability: the minimum of the defined values among the issuing handler's own grant expiry, the role's `ttl` (a duration added to now; dropped if unrepresentable) and the caller capability's expiry. A bound with no expiry constrains nothing; if none is defined the token has no expiry. — **Home:** ROLE §5.3.

*See also:* [MIN_DEFINED](#mindefined), [role-derived capability](#role-derived-capability), [expires_at](#expiresat)

<a id="top-level"></a>
### top-level

*Also:* top-level controller, top-level cert, quorum link, top-level verification

1. *(EXTENSION-IDENTITY)* Of a cert or controller: one whose `attesting` is the quorum itself, signed K-of-N. A chain walk ends at such a cert, the 'quorum link'. — **Home:** IDENTITY §2.3.

2. *(EXTENSION-IDENTITY)* Of a verification: the outermost run of `identity_verify_cert`. A verification reached from inside it joins it, and verdicts are kept only for its length. — **Home:** IDENTITY §3.6. ***Definition owed.***

*See also:* [quorum](#quorum), [sub-controller](#sub-controller), [verified once](#verified-once)

<a id="top-level-type-namespace"></a>
### top-level type namespace

*Also:* top-level namespace, type namespace

*(NTS)* One of the top-level prefixes of type names (`primitive/*`, `core/*`, `compute/*`, `system/*`), chosen by what kind of type it is, not by which extension defines it. — **Home:** NTS §2.7.
*Not to be confused with:* Not a tree path root: these are prefixes of type names.

*See also:* [system/type/name](#system-type-name)

<a id="total"></a>
### total

1. *(core)* Of a function: it always returns a value from its declared range and never fails. `canonicalize` is total: it returns a canonical path or NEVER_MATCH, and each consumer of NEVER_MATCH is told what to do with it. — **Home:** core §5.4.

2. *(EXTENSION-QUERY)* In a query result: the exact number of matching entities after capability filtering, across all pages, not only the current page. — **Home:** QUERY §4.3.
   *Not to be confused with:* Not the raw index count: entities the caller may not see are not counted.

*See also:* [NEVER_MATCH](#nevermatch), [total handler](#total-handler), [count](#count), [per-result capability filtering](#per-result-capability-filtering)

<a id="total-handler"></a>
### total handler

*(core)* A handler registered at a catch-all pattern, so that at its peer no path is unregistered. — **Home:** core §3.3.

*See also:* [total](#total)

<a id="tracked-root"></a>
### tracked root

*Also:* trie root tracking, on-demand construction, incremental maintenance, system/tree/root/{P}, direct pointer, invalidation, revision exclude, rebuild-wins on divergence

*(EXTENSION-TREE)* The current trie root a peer keeps for a configured prefix, either rebuilt on demand or updated on every write. It is derived state: it must follow the tree, and if it disagrees with a rebuild on startup the rebuild wins. — **Home:** TREE §3.4.

*See also:* [tracking-config](#tracking-config), [operational state](#operational-state), [canonical](#canonical), [snapshot](#snapshot)

<a id="tracking-config"></a>
### tracking-config

*Also:* system/tree/tracking-config, hot-reload, startup discovery, self-guard, structural summary consumer

*(EXTENSION-TREE)* The entity, stored at `system/tree/tracking-config/{name}`, that asks a peer to keep a tracked root for a prefix. The structural summary consumer watches these, builds or drops tries as they change, rediscovers them at startup, and ignores writes to `system/tree/root/*`. — **Home:** TREE §3.4.1a.

*See also:* [tracked root](#tracked-root), [prefix](#prefix)

<a id="trailing-slash"></a>
### trailing slash

*(core)* A trailing `/` on a `get` request path asks for a listing of the entries under that prefix. Entities are never bound at a path that ends in `/`. — **Home:** core §1.4.
*Not to be confused with:* Not a directory marker in a filesystem: a path can both hold an entity and have children.

*See also:* [tree](#tree), [listing](#listing)

<a id="transfer-protocol"></a>
### transfer protocol

*Also:* sync protocol, sync phases, Status Exchange, Relationship Check, Transfer, Integration, transfer granularity

*(EXTENSION-REVISION)* How two peers synchronize a versioned prefix, in four phases: exchange heads, work out whether each is in sync, ahead, behind or diverged, transfer the missing version entries and then the entities they reference, and integrate by fast-forward or merge. — **Home:** REVISION §7.1.
*Not to be confused with:* Not a separate wire protocol: each phase is an ordinary revision operation (`status`, `fetch`, `fetch-entities`, `merge`). Not core synchronization of cached data.

*See also:* [fetch](#fetch), [pull](#pull), [push](#push), [merge](#merge), [synchronization](#synchronization)

<a id="transform"></a>
### transform

*Also:* transforming, result_transform, system/continuation/transform, transform_ops, transform op, deref_included, resource_extract, target_extract

1. *(CBOR)* To author a derived entity on purpose. It gets a new content hash and the publisher signs it as their own; it is not a breach of entity fidelity. Relaying and re-encoding, by contrast, must keep the original bytes. — **Home:** CBOR §5.4.

2. *(EXTENSION-CONTINUATION)* In a continuation: the optional structural navigation applied to an arriving result before dispatch — `extract`, then `select`, then the bounded field operations of `transform_ops`, then the `*_extract` fields that can set the dispatched request's target, operation and resource. — **Home:** CONTINUATION §2.2.
   *Not to be confused with:* Not the core 'transform' (authoring a derived entity) and not a computation: no conditionals, loops, regular expressions or tree reads.

*See also:* [entity fidelity](#entity-fidelity), [content hash](#content-hash), [extract](#extract), [select](#select), [dotted path](#dotted-path), [best-effort rule (transforms)](#best-effort-rule-transforms), [dispatch mode](#dispatch-mode)

<a id="transition"></a>
### transition

*Also:* system/history/transition, transition recording

*(EXTENSION-HISTORY)* The history extension's record of one change at one path, or one audited read: the event type, new and previous hashes, the author, the authorizing capability (and the caller's when different), handler, operation, time, chain_id, and the hash of the previous transition. It is content-addressed and kept in the content store. — **Home:** HISTORY §2.1.
*Not to be confused with:* Not a state-machine transition: a record of one write at one path.

*See also:* [transition chain](#transition-chain), [head pointer](#head-pointer), [execution context](#execution-context), [event type](#event-type)

<a id="transition-chain"></a>
### transition chain

*Also:* history chain, previous

*(EXTENSION-HISTORY)* The hash-linked list of a path's transitions: each transition's previous field holds the hash of the one before it, and walking from the head pointer gives the path's complete history. The chain is never rewritten. — **Home:** HISTORY §3.1, §3.3.
*Not to be confused with:* Not a capability or causal chain: one path's write history.

*See also:* [transition](#transition), [head pointer](#head-pointer), [prune](#prune)

<a id="transition-written"></a>
### transition-written

*Also:* transition write

*(EXTENSION-NETWORK)* Written to the tree only when a value changes state, never on a periodic tick; said of system/peer/status and of failing_since. Routine freshness stays inside the implementation. — **Home:** NETWORK §5.4.1.

*See also:* [system/peer/status](#system-peer-status), [write amplification](#write-amplification), [retry schedule](#retry-schedule)

<a id="transport"></a>
### transport

*(core)* The ordered, reliable byte stream a channel binding runs over — TCP, a WebSocket, a QUIC stream, or another. Message boundaries of the transport carry no meaning. — **Home:** core §4.0.
*Not to be confused with:* Not the channel binding: the binding provides security over the transport; the transport only carries bytes.

*See also:* [channel binding](#channel-binding), [frame](#frame), [truncated](#truncated), [transport message](#transport-message), [transport reentry contract](#transport-reentry-contract)

<a id="transport-message"></a>
### transport message

*(core)* The unit a binding protects and delimits — a one-byte type (`DATA` or `CLOSE`) followed by a body. — **Home:** core §4.0.
*Not to be confused with:* Not a protocol frame: a frame may span several DATA messages.

*See also:* [transport](#transport)

<a id="transport-profile"></a>
### transport profile

*Also:* profile, profile entity, system/peer/transport/<profile-name>, transport-profile family, self-publication, profile-less peer

*(EXTENSION-NETWORK)* An entity advertising one way a peer can be reached, at system/peer/transport/{peer_id_hex}/{profile-id}; its type names the transport family (tcp, websocket, webrtc, http, http-poll, quic) and it states what the wire carries and how fresh its data is. A peer should publish one per transport it accepts, but consumers must not assume one exists. — **Home:** NETWORK §6.5.
*Not to be confused with:* Not a core transport: the core's transport is the byte stream a channel runs over; a profile is a published advertisement.

*See also:* [profile selection](#profile-selection), [transport set](#transport-set), [positional authority](#positional-authority), [supported_ops](#supportedops), [reachability class](#reachability-class)

<a id="transport-reentry-contract"></a>
### transport reentry contract

*(core)* A handler may send requests, including to the peer whose request it is serving, and the transport must not serialize on inbound state while it does. — **Home:** core §6.11.

*See also:* [transport](#transport)

<a id="transport-set"></a>
### transport set

*Also:* system/peer/transport-set, signed empty set, published_at, signature carriage, signed false statement

*(EXTENSION-NETWORK)* A peer's signed, expiring, complete list of its transport profiles, carried inline, bound at /{peer_id}/system/peer/transport-set. Anyone may serve it; a consumer verifies it against the peer id, rejects a lower seq, treats an expired set as no answer, and reads an empty set as a signed statement that the peer is not directly dialable. — **Home:** NETWORK §6.5.1c.
*Not to be confused with:* Not a cache entry the server vouches for: serving a set confers no authority.

*See also:* [transport profile](#transport-profile), [seq](#seq), [predecessor](#predecessor), [positional authority](#positional-authority), [withdraw path](#withdraw-path)

<a id="transport-agnostic-reads"></a>
### transport-agnostic reads

*(EXTENSION-REGISTRY)* The peer-issued backend reads a registry with the ordinary tree and content reads against the registry peer, and neither knows nor chooses whether that peer is reached by HTTP polling of static files or a live connection; reaching it is the transport layer's job. — **Home:** REGISTRY §6a.1.

*See also:* [peer-issued](#peer-issued), [origin](#origin), [transport](#transport)

<a id="transport-error-seam"></a>
### transport-error seam

*Also:* transport seam

*(EXTENSION-NETWORK)* The path on which a single transport error on a connection believed active evicts the connection and demotes the peer to suspect with reason transport-error. Losing the connection does not cancel the escalation to disconnected. — **Home:** NETWORK §5.4a. ***Definition owed.***

*See also:* [suspect](#suspect), [reason](#reason), [seam](#seam)

<a id="transport-fallback-loop"></a>
### transport-fallback loop

*Also:* original name, is_fallback_reresolve

*(EXTENSION-REGISTRY)* When a peer's cached transport endpoints fail, the dispatcher re-resolves the original name that produced the peer's binding, kept in session state, to refresh the endpoints, then retries. So resolution runs on transport failure, not only on first contact, and may refresh before the ttl expires. — **Home:** REGISTRY §2.3.

*See also:* [resolve / resolution](#resolve-resolution), [transports](#transports), [resolution-log](#resolution-log)

<a id="transport-trusted"></a>
### transport-trusted

*Also:* served listing artifact, listing is a menu

*(EXTENSION-REGISTRY)* Trusted only because of who served it, with nothing the consumer can verify, as with a served listing of a registry's names. Such an artifact must not be presented as authoritative; each listed name must be resolved through the signed root first. — **Home:** REGISTRY §6a.3a. ***Definition owed.***

*See also:* [walk](#walk), [origin](#origin)

<a id="transports"></a>
### `transports`

*(EXTENSION-REGISTRY)* The binding field listing, in preferred order, how to reach the target: each element is a bare `system/hash` naming a transport profile entity defined by the network extension. It is a cached hint, not the substance of the binding; a peer-issued binding must carry at least one, and the registry must serve the profiles it names. — **Home:** REGISTRY §3, §6a.3.
*Not to be confused with:* Not endpoint objects or addresses: inline maps are refused.

*See also:* [transport-fallback loop](#transport-fallback-loop), [peer-issued](#peer-issued)

<a id="tree"></a>
### tree

*Also:* tree_id

*(EXTENSION-TREE)* A set of path-to-hash bindings together with a root structure and a context. The default tree, staging trees and view trees are all trees in this sense and take the same operations. — **Home:** TREE §2.3.

*See also:* [entity tree](#entity-tree), [content store](#content-store), [trailing slash](#trailing-slash), [universal entity tree](#universal-entity-tree), [view](#view), [tree handler](#tree-handler), [listing](#listing), [root structure](#root-structure), [context](#context), [default tree](#default-tree)

<a id="tree-handler"></a>
### tree handler

*(core)* The handler through which every tree read and write goes, with two operations, `get` and `put`. — **Home:** core §6.3.

*See also:* [tree](#tree)

<a id="tree-bound"></a>
### tree-bound

*Also:* tree-bound entity, tree-bound entry

*(EXTENSION-QUERY)* Of an entity: bound at one or more tree paths, as opposed to held only in the content store. Tree scope returns only tree-bound entities, and each has a path. — **Home:** QUERY §2.1. ***Definition owed.***

*See also:* [content-only entity](#content-only-entity), [type index](#type-index), [scope](#scope)

<a id="tree-change-event"></a>
### tree-change event

*(core)* The event fired when a write changes the binding at a path. Re-binding a path to the hash it already holds fires none. — **Home:** core §6.10.

*See also:* [emit](#emit), [content-store event](#content-store-event), [tree](#tree)

<a id="tree-write-time-validation"></a>
### tree-write-time validation

1. *(EXTENSION-TYPE)* The optional deployment pattern in which, on `system/tree:put`, the tree handler calls `system/type:validate` on the entity under its own authority before committing the write. The writer needs only the `put` grant. — **Home:** TYPE §9.

2. *(EXTENSION-TYPE)* A deployment pattern in which, on `system/tree:put`, the tree handler dispatches `system/type:validate` over the entity before committing it. The writer needs only the `put` grant on the tree path; the tree handler calls the type handler under its own authority. — **Home:** TYPE §9.

<a id="trickle-ice"></a>
### trickle ICE

*(EXTENSION-SIGNALING)* Sending ICE candidates one by one as they are gathered (RFC 8838) instead of waiting to include them in the offer; in the WebRTC substrate it is the only candidate path. — **Home:** SIGNALING §6.5.

*See also:* [candidate](#candidate), [session_id](#sessionid), [WebRTC substrate](#webrtc-substrate)

<a id="trie"></a>
### trie

*Also:* HAMT, trie node, system/tree/snapshot/node, bitmap, empty-root node, trie parameters, bitWidth, bucketSize

*(EXTENSION-TREE)* The content-addressed structure a snapshot's root points to: trie nodes, each a 32-bit bitmap plus a dense list of buckets and links, routed by hashes of relative keys. Its root hash identifies the binding set; its parameters are fixed by the spec and never configurable. — **Home:** TREE §3.1.
*Not to be confused with:* Not a path trie: positions follow key hashes, not path segments, so a path prefix is not a subtree.

*See also:* [bucket](#bucket), [link](#link), [hash-keyed routing](#hash-keyed-routing), [canonical](#canonical), [root](#root), [snapshot](#snapshot)

<a id="trie-relative-path"></a>
### trie-relative path

*Also:* relative_path, prefix-relative path, result path convention

*(EXTENSION-REVISION)* A path inside a version's trie, relative to the versioned prefix rather than absolute. Every path in revision results and conflict entities, and every path merge configuration is matched against, is trie-relative, so two peers versioning the same content at different prefixes see the same paths. — **Home:** REVISION §4.
*Not to be confused with:* A deliberate exception to 'absolute paths at every layer': the caller's `prefix` supplies the absolute part.

*See also:* [prefix](#prefix), [absolute path](#absolute-path), [subject](#subject), [prefix-relative key](#prefix-relative-key), [relative path](#relative-path)

<a id="trigger"></a>
### trigger

*Also:* Trigger mode, fresh external trigger

1. *(EXTENSION-CONTINUATION)* The dispatch mode in which a continuation dispatches its stored params and ignores the arriving result. — **Home:** CONTINUATION §2.1.

2. *(EXTENSION-CONTINUATION)* The delivery or event that reaches a continuation and makes it advance. A trigger reaches a continuation; it does not own it or lend it authority. — **Home:** CONTINUATION §3.1b. ***Definition owed.***

*See also:* [dispatch mode](#dispatch-mode), [reactive trigger](#reactive-trigger), [advance authority](#advance-authority), [fresh root](#fresh-root)

<a id="trigger-point"></a>
### trigger point

*(core)* One of the two moments at which the capability policy table is consulted: at the handshake (to deliver grants up front) and at `system/capability:request` (to bound a later request). An empty policy entry acts differently at each. — **Home:** core §4.4.

*See also:* [policy entry](#policy-entry), [withdrawal form](#withdrawal-form), [union](#union)

<a id="truncated"></a>
### truncated

*Also:* truncation, truncated mod

1. *(core)* Said of a direction of a session that ended without a received `CLOSE` message, whatever the binding reports. — **Home:** core §4.0.
   *Not to be confused with:* Not a short read or cut-off buffer: it is about how the stream ended.

2. *(EXTENSION-COMPUTE)* Of integer mod: the remainder of division rounded toward zero, whose sign matches the left operand, so mod(-7, 3) is -1. — **Home:** COMPUTE §2.2.

*See also:* [transport](#transport), [channel binding](#channel-binding), [signed-default](#signed-default)

<a id="trust"></a>
### trust

*Also:* trusted relationship, trust relationship

*(EXTENSION-COMPUTE)* Of budget reporting: a caller's own decision to believe the budget_consumed another peer reports and deduct it. It is not a protocol requirement; without it, each peer enforces its own budget. — **Home:** COMPUTE §5.3. ***Definition owed.***
*Not to be confused with:* Not a PKI trust relationship.

*See also:* [trust signal](#trust-signal), [budget](#budget), [trust anchor](#trust-anchor)

<a id="trust-anchor"></a>
### trust anchor

*Also:* sole trust anchor, distinct anchors, trust_anchor, accepted_trust_anchors, trust-anchor variant, trust root

1. *(core)* What makes an owner capability authoritative — either its detached signature, or the peer's own write authority over its local tree for an unsigned policy entry. — **Home:** core §6.9a.0.

2. *(EXTENSION-GROUP)* For a group's contacts, the quorum-publish attestation they cached, against which they check compromise-recovery rotations of the group's handle. — **Home:** GROUP §7.3. ***Definition owed.***
   *Not to be confused with:* Not the core sense (what makes an owner capability authoritative).

3. *(EXTENSION-NETWORK)* In http-poll fetching: what a consumer relies on instead of the host, namely the content hash for fetched bytes and, where present, the signature on the manifest. — **Home:** NETWORK §6.5.5.
   *Not to be confused with:* Not a root CA certificate.

4. *(EXTENSION-REGISTRY)* The `trust_anchor` value on a resolution result, and the filter in `accepted_trust_anchors`: a variant naming which authority the receiver must validate the binding against — for example `self_certifying`, `local_name`, `dns_txt:{zone}`, `well_known_url:{domain}`, `peer_issued:{registry_peer_id}` or `out_of_band`. Backends may add variants. — **Home:** REGISTRY §2.4, §2.4.1.
   *Not to be confused with:* Not a root key or certificate: in this sense it is a label naming which authority vouches for the binding.

*See also:* [trust](#trust), [quorum-publish](#quorum-publish), [pure-body rehash](#pure-body-rehash), [signed_pointer](#signedpointer), [receiver](#receiver), [peer-issued](#peer-issued), [self-certifying](#self-certifying), [out-of-band](#out-of-band), [pin](#pin), [trust-anchor floor](#trust-anchor-floor)

<a id="trust-boundary"></a>
### trust boundary

*Also:* trust layer

*(EXTENSION-TREE)* In a trie walk: the line between a store the walker filled itself, where a partial walk may be requested, and bytes a counterparty chose to serve, where no partial walk exists. — **Home:** TREE §3.8. ***Definition owed.***

*See also:* [walk](#walk), [incomplete_walk](#incompletewalk), [math contract](#math-contract)

<a id="trust-contract"></a>
### trust contract

*Also:* transitive trust, transitive following

*(EXTENSION-SUBSTITUTE)* The rules for trusting substitute sources: every entry must be signed by its source peer and is checked when consulted; an entry speaks only for that peer's content; metadata inside fetched bytes is never followed as a new chain; and a hash with no claimed source is not substituted. — **Home:** SUBSTITUTE §4.

*See also:* [content-trust](#content-trust), [substitute source](#substitute-source), [operator-trust override](#operator-trust-override), [bare-hash query](#bare-hash-query)

<a id="trust-on-first-use"></a>
### trust on first use

*Also:* TOFU, TOFU + supersedes

1. *(core)* Of a dial by address alone: the dialler sends nothing after the exchange until its caller has accepted the peer ID it received, as with SSH's `known_hosts`. — **Home:** core §4.7.

2. *(EXTENSION-DISCOVERY)* In discovery: a candidate with no identity hint is admitted on trust on first use — the user's grant decision is the only trust anchor. For the rendezvous backend this is the ceiling, not a fallback. — **Home:** DISCOVERY §2.2.1.

3. *(EXTENSION-IDENTITY)* In the identity extension: trust on first use of another identity. At first contact the contact's handle and quorum are accepted, and later changes count only along `supersedes` chains signed by the party that was authoritative before. — **Home:** IDENTITY §12.4.
   *Not to be confused with:* Not the core's connection-level TOFU of a dialled address.

*See also:* [trust](#trust), [trust anchor](#trust-anchor), [identity_hint](#identityhint), [grant-prompt flow](#grant-prompt-flow), [rendezvous backend](#rendezvous-backend), [out-of-band re-establishment](#out-of-band-re-establishment)

<a id="trust-signal"></a>
### trust signal

*(core)* Information a caller may rely on for accounting but never for authorization, such as a reported `budget_consumed`. — **Home:** core §3.3.

*See also:* [trust](#trust)

<a id="trust-anchor-floor"></a>
### trust-anchor floor

*(EXTENSION-REGISTRY)* The registry key form every resolver must support: an Ed25519 identity-multihash peer id, whose digest is the public key, so configuration need carry only the peer id. — **Home:** REGISTRY §6a.5.

*See also:* [floor](#floor), [trust anchor](#trust-anchor)

<a id="trustsquorum"></a>
### `trusts_quorum`

*Also:* trusted_quorum_id

*(EXTENSION-IDENTITY)* The peer-config field naming the one quorum an agent trusts as its identity's authority. It is the agent's anchor for its own identity, and the identity is keyed by it. — **Home:** IDENTITY §3.2. ***Definition owed.***

*See also:* [peer-config](#peer-config), [anchor](#anchor), [quorum](#quorum), [resolve_controller_for_grants](#resolvecontrollerforgrants)

<a id="truthy"></a>
### truthy

*Also:* falsy, truthiness

*(EXTENSION-COMPUTE)* How compute reads a value as a condition: null, false, 0, the empty string and the empty array are false, and every other value is true. — **Home:** COMPUTE §4.5.
*Not to be confused with:* Not JavaScript's or Python's rule: an empty map is not in the false list, so it is true.

*See also:* [special form](#special-form)

<a id="try"></a>
### try

*Also:* system/substitute/<type>:try, system/substitute/try-request, wrong_substitute_type

*(EXTENSION-SUBSTITUTE)* The operation every substitute convention handler provides: given the full source entry and the wanted hash, return the bytes, not-found, or an error. The consumer verifies the bytes against the hash. A handler must refuse an entry whose type is not its own, before fetching anything. — **Home:** SUBSTITUTE §6.

*See also:* [convention](#convention), [chain](#chain), [substitute source](#substitute-source)

<a id="ttl"></a>
### ttl

*Also:* sticky, issued_at + ttl, default_ttl, max_ttl

1. *(EXTENSION-REGISTRY)* On a registry binding: a lifetime in milliseconds counted from `issued_at`, after which the binding must not be used. Null means sticky until revoked or removed, which only the local-trust kinds may use; a peer-issued binding must carry a finite ttl, because it is the only bound on a revocation an origin withholds. — **Home:** REGISTRY §3, §6a.3.
   *Not to be confused with:* Not only a DNS-style cache hint: on a binding it is an expiry, and it bounds how long a withheld revocation goes unnoticed.

2. *(EXTENSION-REGISTRY)* On a resolution result or a service advertisement: a duration in milliseconds for which the positive result may be cached. — **Home:** REGISTRY §2.1, §3b. ***Definition owed.***

3. *(core)* A lifetime in milliseconds, converted to an `expires_at` by adding it to the creation time. Zero means expire immediately; absence means no bound. — **Home:** core §5.6.
   *Not to be confused with:* Not a cache lifetime.

*See also:* [bounds](#bounds), [timestamp](#timestamp), [MIN_DEFINED](#mindefined), [`bounds.ttl`](#bounds-ttl), [neg_ttl](#negttl), [resolver ceiling](#resolver-ceiling), [withheld revocation](#withheld-revocation), [renew-request](#renew-request)

<a id="ttlhops"></a>
### `ttl_hops`

*Also:* ttl_exhausted, self-bounding

*(EXTENSION-RELAY)* A count on a relay envelope limiting how many relay hops it may take: each relay decrements it and refuses with `ttl_exhausted` at zero. It is the relay's loop bound, separate from the inner request's `bounds.ttl`, which the relay cannot read. — **Home:** RELAY §3.1.

*See also:* [hop](#hop), [await_stack](#awaitstack), [relay envelope](#relay-envelope)

<a id="two-empties"></a>
### two empties

*Also:* two-empties discriminator

*(core)* For an operation that does not require a resource, a request with no `resource` and a request whose `resource` is present but excludes everything are different requests, and must get different answers. — **Home:** core §3.3.

*See also:* [resource](#resource)

<a id="two-address-space-mode"></a>
### two-address-space mode

*(core)* A network whose peers use different home content-hash formats, so the same input yields different content hashes and does not converge. It is experimental; bridging it needs a translator outside the core. — **Home:** core §1.2. ***Definition owed.***

*See also:* [content hash](#content-hash), [home format](#home-format), [content address space](#content-address-space)

<a id="two-hop"></a>
### two-hop

*Also:* two hops, TREE_GET leaf route, two-hop (tree leaf route)

*(EXTENSION-NETWORK)* Reading a path over http-poll takes two requests: the tree leaf URL returns the hash bound at the path, and the content URL for that hash returns the entity. Returning the entity itself from the tree route is non-conformant, because it would store a copy per path. — **Home:** NETWORK §6.5.3.1.

*See also:* [three-prefix URL space](#three-prefix-url-space), [dedup](#dedup), [tree](#tree)

<a id="two-layer-storage"></a>
### two-layer storage

*Also:* tree pointer, by-name pointer, by-request pointer, binding body, head binding, live index

*(EXTENSION-REGISTRY)* The storage pattern for registry records: an immutable, content-addressed body at a hash-keyed path, plus a mutable tree pointer at a name-keyed path holding the hash of the current head body. The pointer is the live index; the bodies, linked by `supersedes`, are the audit history. — **Home:** REGISTRY §6.3.

*See also:* [supersedes chain](#supersedes-chain), [pending-binding](#pending-binding), [name-path safety](#name-path-safety), [binding](#binding)

<a id="two-level-authorization"></a>
### two-level authorization

*Also:* two-level authorization model

*(core)* Every request needs two checks to pass: at dispatch, a grant must cover the handler, operation and peer; then the handler checks each path it touches. — **Home:** core §5.4.
*Not to be confused with:* Not two-factor authentication.

*See also:* [grant](#grant), [handler](#handler)

<a id="two-tier-sync"></a>
### two-tier sync

*(EXTENSION-IDENTITY)* How an identity's public records reach contacts: contacts pull two subtrees from the identity's peer, its public certs and its quorum's records. What the two tiers are is not stated. — **Home:** IDENTITY §5.2. ***Definition owed.***

*See also:* [three-tier sync](#three-tier-sync), [audience](#audience)

<a id="type"></a>
### type

*Also:* type entity, type path

*(core)* The `type` field of an entity: the name of the type its data follows. With `data`, it is what the content hash covers. — **Home:** core §1.1. ***Definition owed.***

*See also:* [type conformance level](#type-conformance-level), [validation](#validation), [top-level type namespace](#top-level-type-namespace), [type definition](#type-definition)

<a id="type-conformance-level"></a>
### type conformance level

*Also:* Level 0, Level 1, Level 2, Level 2+

*(core)* How far a peer takes part in the type system: 0 Unaware, 1 Aware (publishes its types), 2 Validating (resolves and structurally validates), 2+ Constrained (adds value constraints through the type extension). Every level types the EXECUTE's own members. — **Home:** core §2.11.
*Not to be confused with:* Not a conformance profile (core §9.0).

*See also:* [level](#level), [type](#type), [validation](#validation), [conformance profile](#conformance-profile)

<a id="type-definition"></a>
### type definition

*(core)* An entity of type `system/type` that describes a data shape. — **Home:** core §2.1.
*Not to be confused with:* Not a programming-language type: the type system is a data-shape description language (NTS §1.6).

*See also:* [type](#type)

<a id="type-graph"></a>
### type graph

*Also:* coherency surface, graph integrity invariants, soundness, cycle detection, storage convention

1. *(EXTENSION-TYPE)* The type definitions taken as a directed graph: each definition is a node, and its `type_ref`, `extends`, `array_of`, `map_of` and constraint references are edges. A type's identity is its content hash; the path it is stored at is only a convention. — **Home:** TYPE §1.4.
   *Not to be confused with:* Not the tree: where a type is stored does not define it.

2. *(EXTENSION-TYPE)* In 'graph integrity invariants': rules every resolution strategy must keep — deterministic name resolution within a peer, cycle detection on the graph, and soundness (every type reachable from a type resolves). — **Home:** TYPE §1.5.

*See also:* [type resolution](#type-resolution), [alias](#alias), [extends](#extends)

<a id="type-index"></a>
### type index

*Also:* type_filter, content-side entry, path annotation

*(EXTENSION-QUERY)* An index from an entity type name to the entities of that type: tree-bound entries `(type, path, hash)` and, where content store scope is supported, content-side entries with a null path. — **Home:** QUERY §2.1.

*See also:* [secondary index](#secondary-index), [field index](#field-index), [query expression](#query-expression)

<a id="type-registry"></a>
### type registry

*(NTS)* The set of type definitions, organized into four top-level namespaces. — **Home:** NTS §2.7. ***Definition owed.***
*Not to be confused with:* Not the registry extension, which maps names to peers.

*See also:* [registry](#registry)

<a id="type-resolution"></a>
### type resolution

*Also:* type resolution strategy, base_path, cross-peer determinism, type_ref: hash / type_ref: name

1. *(NTS)* Following a type's `extends` and generic parameters to a concrete definition; depth should be limited to 64 and cycles must be detected. — **Home:** NTS §6.6; core §7.5.

2. *(EXTENSION-TYPE)* Finding the type definition a type name refers to, by a strategy the implementation chooses: path-convention lookup at `system/type/{name}` (the default, and the only one required), a configurable base path, a query over `system/type` entities, or lookup by content hash. Within one peer it must be deterministic; two peers may resolve one name to different definitions. — **Home:** TYPE §1.5.
   *Not to be confused with:* Not a global registry lookup: name resolution is per peer, and only a reference by hash resolves identically everywhere.

*See also:* [resolve / resolution](#resolve-resolution), [type graph](#type-graph), [alias](#alias)

<a id="type-pattern-constraint"></a>
### type-pattern constraint

*Also:* `system/type/constraint/type-pattern`

*(EXTENSION-TYPE)* A hash or path field must refer to an entity whose type matches a pattern (exact, subtree `prefix/*`, or `*`). A path is checked at write time only, and an unresolvable referent passes with a warning. — **Home:** TYPE §4.6.
*Not to be confused with:* Not a regex and not the registry's name glob: `x*z` is an exact match here.

*See also:* [standard constraint](#standard-constraint)

<a id="type-system-annotation"></a>
### type-system annotation

*(EXTENSION-COMPUTE)* What int and uint are in compute: labels on a value used for typing and constraints, not separate value types. Arithmetic works on 64-bit patterns, and a value's label follows its CBOR major type. — **Home:** COMPUTE §2.2.
*Not to be confused with:* Not a value type as in Go or Rust: a uint does not stay uint through arithmetic.

*See also:* [signed-default](#signed-default), [sign-agnostic](#sign-agnostic)

<a id="u-section"></a>
## U

<a id="unevaluatedfields"></a>
### `unevaluated_fields`

*(EXTENSION-TYPE)* The list, in a validation result, of open-type fields on the type definition or its field-specs that the validator saw but could not interpret, such as `constraints` on a peer without the type extension. — **Home:** TYPE §8.4.
*Not to be confused with:* A `valid: true` result with unevaluated fields is a structural pass only.

*See also:* [unknown_constraint](#unknownconstraint), [open type](#open-type)

<a id="unhandled-failure"></a>
### unhandled failure

*(EXTENSION-CONTINUATION)* A chain failure that is neither broadcast on an observable surface nor handled by a re-arming loop; only these must produce a chain-error marker. A chain that fails by design is expected to handle its own failure through `on_error`. — **Home:** CONTINUATION §3.4.

*See also:* [chain-error marker](#chain-error-marker), [on_error](#onerror)

<a id="unified-rotation-flow"></a>
### unified rotation flow

*Also:* unified-attestation rotation flow, rotation flow

*(EXTENSION-GROUP)* The pair of records produced when a group's quorum changes: a quorum-update attestation signed by the current quorum and a fresh quorum-publish attestation reflecting the new signer set. — **Home:** GROUP §5.2.

*See also:* [quorum-update](#quorum-update), [quorum-publish](#quorum-publish), [change_role](#changerole), [chained quorum-update ordered writes](#chained-quorum-update-ordered-writes)

<a id="uninstall"></a>
### uninstall

*Also:* system/compute:uninstall

*(EXTENSION-COMPUTE)* It removes a subgraph from reactive evaluation by clearing its dependencies, deleting its metadata and releasing the retained chain. The expression entities stay in the tree. — **Home:** COMPUTE §3.4.

*See also:* [uninstall](#uninstall)

<a id="union"></a>
### union

1. *(core)* At the handshake, the grant delivered to a peer is the union of the floor grants and that peer's matched policy entry. A later capability request is checked the opposite way, as a subset of what is held. — **Home:** core §4.4.

2. *(NTS)* A field-spec listing variant field-specs; a value is valid if it matches one of them, and the first match wins. — **Home:** NTS §4.2.
   *Not to be confused with:* Not a C union or a tagged sum type: nothing on the wire says which variant matched.

*See also:* [trigger point](#trigger-point), [policy entry](#policy-entry), [subset-validation](#subset-validation)

<a id="universal-address-space"></a>
### universal address space

*(core)* The single path space in which every path is absolute and rooted at a peer ID, so any peer's data has one address everywhere, even for identities this peer cannot verify. — **Home:** core §1.4. ***Definition owed.***

*See also:* [universal entity tree](#universal-entity-tree)

<a id="universal-dereferencing"></a>
### universal dereferencing

*(NTS)* Every type reference, including a primitive, resolves to a type entity in the tree, with no special cases. — **Home:** NTS §2.1.

*See also:* [dereference](#dereference)

<a id="universal-entity-tree"></a>
### universal entity tree

*(core)* The union of all peers' authoritative data. No peer holds it; each holds a local view that is complete for its own namespace and partial for others. — **Home:** core §1.4.

*See also:* [local view](#local-view), [path](#path), [peer id](#peer-id), [tree](#tree), [universal address space](#universal-address-space), [universal tree](#universal-tree)

<a id="universal-tree"></a>
### universal tree

*(EXTENSION-TREE)* A tracking or publishing prefix of `/`: every path in the peer's tree across every peer namespace it holds. Trimming its prefix does nothing, so its keys are full absolute paths. — **Home:** TREE §3.1.
*Not to be confused with:* Not the universal entity tree: that is the union of all peers' data, which no peer holds; this is what one peer holds.

*See also:* [prefix](#prefix), [absolute_prefix](#absoluteprefix), [universal entity tree](#universal-entity-tree), [local view](#local-view)

<a id="unknown-field"></a>
### unknown field

*(core)* A field in an entity's `data` that its type does not define. It must be kept on storage and forwarding and is never a reason to reject; stripping it makes a different entity with a different hash. — **Home:** core §2.10.
*Not to be confused with:* Not something to drop: unlike many formats, ignoring means keeping and forwarding. Fields inside a restriction are the exception — not understood means fail closed.

*See also:* [open type](#open-type), [entity fidelity](#entity-fidelity), [content hash](#content-hash), [MUST-ignore](#must-ignore)

<a id="unknownconstraint"></a>
### `unknown_constraint`

*(EXTENSION-TYPE)* The violation kind for a constraint the validator could not evaluate: no handler matched its type, its dispatch failed, or the standard handler did not recognize the type or format name. It is never reported as a pass. — **Home:** TYPE §1.2.

*See also:* [violation](#violation), [fail-closed](#fail-closed)

<a id="unprotected-request"></a>
### unprotected request

*(core)* A request the channel does not protect from replay: one carried for an author other than the session's peer, or any authored request on a binding that is not secure. It must carry `expires_at`. — **Home:** core §4.2a.
*Not to be confused with:* Not an unsigned or unauthenticated request: it is signed; only replay protection is missing.

*See also:* [carried request](#carried-request), [expires_at](#expiresat), [channel binding](#channel-binding), [once](#once)

<a id="unreadable"></a>
### unreadable

*Also:* readable, grant_readable

1. *(core)* Of a grant: not in the shape the verifier can read (a missing required dimension, a scope that is not a map of string lists, and so on). An unreadable grant grants nothing. — **Home:** core §3.6.
   *Not to be confused with:* Not a permission error on reading data.

2. *(core)* A grant entry can also be unreadable for one handler only, when its `constraints` carries a key that handler does not declare; that handler skips it. — **Home:** core §5.6.

*See also:* [grant](#grant), [target handler](#target-handler)

<a id="unresolvable"></a>
### unresolvable

1. *(core)* A link in a capability chain whose parent cannot be found through the request's view; revocation checking treats it as revoked. — **Home:** core §5.1. ***Definition owed.***

2. *(core)* Of a grantee: a capability's `grantee` that does not resolve to a present `system/peer` entity (`unresolvable_grantee`). — **Home:** core §3.3.

*See also:* [view](#view), [grantee](#grantee)

<a id="unwrapped-surface"></a>
### unwrapped surface

*Also:* mailbox protocol, non-entity protocol, unwrapped error codes

*(EXTENSION-SIGNALING)* The non-entity signaling protocol a public deployment speaks: length-prefixed CBOR over TCP, strictly alternating request and response, no TLS, no authentication, a closed set of error strings, and a separate STUN listener for reflection. — **Home:** SIGNALING §9.

*See also:* [surface](#surface), [wrapped surface](#wrapped-surface), [rate limiting](#rate-limiting), [linkability leak](#linkability-leak), [deployment](#deployment)

<a id="uri"></a>
### URI

*Also:* uri (EXECUTE), peer-relative URI

*(core)* An `entity://` address naming a peer and a path. In a request it routes to a handler by longest prefix; the resource targets, not the URI, say what is authorized. — **Home:** core §1.4.
*Not to be confused with:* Not a web URL: there is no host or port; the authority part is a peer ID.

*See also:* [path](#path), [target](#target), [handler](#handler), [entity URI](#entity-uri)

<a id="v-section"></a>
## V

<a id="v7-only-configuration"></a>
### V7-only configuration

*Also:* V7-only, running without the identity extension

*(EXTENSION-IDENTITY)* Running the core without the identity extension: each peer's identity is its own keypair, on one device with one key, and there is no recovery or rotation. — **Home:** IDENTITY §11.1.

<a id="valid"></a>
### `valid`

*Also:* valid: true, validate-result, strict caller, lenient caller

*(EXTENSION-TYPE)* The boolean of a validation result: true only when every check the validator ran passed and none was left unevaluated as a constraint. The result is a report, not a verdict: what to accept is the caller's policy, and a failed validation is still a successful response. — **Home:** TYPE §1.2.
*Not to be confused with:* Not 'fully checked': fields the validator could not interpret are listed in `unevaluated_fields`.

*See also:* [violation](#violation), [unknown_constraint](#unknownconstraint), [unevaluated_fields](#unevaluatedfields)

<a id="validate-peer-check"></a>
### validate-peer check

*Also:* validate-peer

*(EXTENSION-RELAY)* A conformance check of the behavioural class: driven over the wire against a running peer, as opposed to a fixture-corpus vector. — **Home:** RELAY §10.1. ***Definition owed.***
*Not to be confused with:* Not a peer-validation operation of the protocol: it is a conformance-testing check, not something a peer runs on another peer.

*See also:* [conformance](#conformance)

<a id="validateabsolutepath"></a>
### `validate_absolute_path`

*(core)* The check every absolute tree path must pass after canonicalization: path character rules hold, it starts with `/`, and its first segment is a valid peer ID. Patterns are not checked by it. Every call site must act on its result. — **Home:** core §5.4.

*See also:* [NEVER_MATCH](#nevermatch), [path](#path)

<a id="validated"></a>
### Validated

*Also:* Validated (code status)

*(core)* A status in the hash-format and key-type tables: the code is allocated and implementations have shown byte-equal results, so a peer may support it. The other statuses are Production, Allocated (validation deferred), Reserved, Never allocated and Experimental range. — **Home:** core §1.2.
*Not to be confused with:* Not 'checked on receipt': this is the maturity of an algorithm code, not the result of validating a value.

*See also:* [key_type](#keytype), [validation](#validation)

<a id="validation"></a>
### validation

*Also:* type validation, validate(r), validated result

1. *(NTS)* The check that an entity conforms to its declared type, run against the type's resolved definition. — **Home:** NTS §7.1.
   *Not to be confused with:* Not signature or capability verification, and not hash validation (core §7.2).

2. *(EXTENSION-REGISTRY)* Of a resolution result: the check the meta-resolver runs on each backend's `resolved` answer before returning it — signature, trust-anchor acceptance and receiver policy. A result that fails is dropped and the next backend is tried. — **Home:** REGISTRY §2.2, §4.1. ***Definition owed.***
   *Not to be confused with:* Not the core's type validation of an entity.

*See also:* [type](#type), [type conformance level](#type-conformance-level), [verify_request](#verifyrequest), [receiver](#receiver), [resolve / resolution](#resolve-resolution), [association check](#association-check)

<a id="validation-boundary"></a>
### validation boundary

*(core)* Every path that reaches the location index, the content store or the tree is validated there, whatever carried it. — **Home:** core §5.4.

*See also:* [boundary](#boundary)

<a id="validation-gate"></a>
### validation gate

*(EXTENSION-SIGNALING)* The signaling extension's acceptance test: two independently written peers in different languages meet in each of the four modes, exchange candidates, and hold a direct punched connection through idle, within a bounded deposit count. — **Home:** SIGNALING §11.5.

*See also:* [single-exchange completion](#single-exchange-completion), [substrate](#substrate), [loopback blindness class](#loopback-blindness-class)

<a id="validity"></a>
### validity

*Also:* validity predicate, not yet valid, expired

*(core)* Whether a time-bounded statement, such as a capability, holds now: with interval [start, end) and allowed clock skew S, it is valid when start < end and start − S ≤ now < end + S. One predicate is used everywhere. — **Home:** core §5.5.

*See also:* [timestamp](#timestamp), [skew](#skew), [expires_at](#expiresat), [verdict](#verdict)

<a id="value-type"></a>
### value type

*Also:* value-type entity

*(EXTENSION-COMPUTE)* A compute type produced by evaluation rather than written as an expression: compute/closure, compute/scope, compute/result and compute/error. Evaluating one returns it unchanged, and a stored one is returned by a lookup, not re-evaluated. — **Home:** COMPUTE §4.7.

*See also:* [expression](#expression), [spreadsheet semantic](#spreadsheet-semantic), [is_error](#iserror), [kind](#kind)

<a id="varint"></a>
### varint

*Also:* LEB128 varint, multicodec, multicodec-style varint, varint expansion

1. *(core)* A variable-length unsigned integer in multicodec-style LEB128, used for every format code (hash format, key type, hash type). Codes 0–127 take one byte; only the minimal encoding is accepted. — **Home:** core §7.3.

2. *(core)* The encoding of every format code (hash format, `key_type`, `hash_type`): codes 0–127 in one byte, larger codes over more bytes with a continuation bit on each non-final byte; a strict subset of multicodec encoding with its own code table. — **Home:** core §7.3.
   *Not to be confused with:* Codes are this protocol's own, not the official multicodec table.

*See also:* [system/hash](#system-hash), [key_type](#keytype)

<a id="vector"></a>
### vector

*Also:* test vector, vector set

1. *(core)* A named conformance check with a stated assertion, which a peer claiming a profile must pass. — **Home:** core §9.5a. ***Definition owed.***
   *Not to be confused with:* Not a mathematical vector.

2. *(CBOR)* In the encoding conformance file: a fixture of input and expected bytes, either `encode_equal` (must produce these canonical bytes) or `decode_reject` (must refuse these bytes). — **Home:** CBOR Appendix E.

*See also:* [conformance profile](#conformance-profile)

<a id="verdict"></a>
### verdict

*Also:* verdict determinism

1. *(core)* The result of capability-chain verification. It must depend only on the chain and its declared inputs, including one evaluation time sampled once, so conformant peers with the same inputs reach the same verdict. — **Home:** core §5.10.

2. *(core)* The result of `verify_request`: one of ALLOW, INVALID, AUTH_DENY or AUTHZ_DENY, each mapped to a status. — **Home:** core §5.2.

3. *(EXTENSION-IDENTITY)* In the identity extension: the result of verifying one statement with `identity_verify_cert`. A statement gets one verdict per top-level verification, reused for its length and kept no longer. — **Home:** IDENTITY §3.6. ***Definition owed.***

4. *(EXTENSION-TREE)* Of a path check: ALLOW or DENY from `check_caller_path` for one operation on one path; a view tree's answer for a path must equal it. — **Home:** TREE §8.5. ***Definition owed.***

*See also:* [verify_request](#verifyrequest), [validity](#validity), [verified once](#verified-once), [statement](#statement), [reader](#reader), [scope](#scope), [effective grants](#effective-grants)

<a id="verifiable"></a>
### verifiable

*Also:* verifiable (key type)

*(core)* A key type a peer verifies signatures under, which is only one whose exact verification this specification states. A peer does not advertise or verify any other. — **Home:** core §7.3.
*Not to be confused with:* Not 'allocated': an allocated key type can still be unverifiable.

*See also:* [key_type](#keytype), [signature](#signature)

<a id="verification"></a>
### verification

*(EXTENSION-SIGNALING)* In signaling: the checks a verifier runs on a collected signed blob — the peer id derived from the public key must equal `signer` (`unusable_key`), `signer` must equal any initiator or responder claim (`signer_mismatch`), and the signature over the signing input must verify (`bad_signature`). — **Home:** SIGNALING §6.3. ***Definition owed.***

*See also:* [signed-blob](#signed-blob)

<a id="verification-context"></a>
### verification context

*Also:* verify_ctx

*(core)* The peer-level services `verify_request` reads, built by the dispatch chain at the wire boundary before any handler is chosen: the store, the tree, the request's view, the session and its binding, the time, skew and `once` offer. — **Home:** core §5.2.

*See also:* [verify_request](#verifyrequest), [view](#view)

<a id="verification-order"></a>
### verification order

*Also:* the order, lowest-numbered failing step

*(core)* The fixed sequence in which a peer runs a request's checks, from member types and the address gate through to the handler, so that one bad request gets the same status and code from every peer. It constrains the status and code emitted, not how the work is scheduled. — **Home:** core §5.2.

*See also:* [member](#member), [operation-existence](#operation-existence), [error code](#error-code)

<a id="verification-pin"></a>
### verification pin

*(EXTENSION-REGISTRY)* In a name of the form `name@X` where `X` decodes as a peer id, `X` is not where to look but a check. The name is resolved through the ordinary chain and the result's peer id must equal `X`; on a mismatch the chain advances. — **Home:** REGISTRY §4.1 step 1a.

*See also:* [pin](#pin)

<a id="verified-once"></a>
### verified once

*Also:* road to the quorum

*(EXTENSION-IDENTITY)* The rule that one identity verification walks a cert's chain once: each link gets every check except a second walk, each statement gets one verdict, and a statement reached again while its own check is in progress does not verify. — **Home:** IDENTITY §3.6.

*See also:* [link](#link), [top-level](#top-level), [verdict](#verdict)

<a id="verifier"></a>
### verifier

*(core)* The party that checks a signature or capability. It verifies under the key of the identity it expects — the author, the granter, the named signer — never under a key the signature entity names or carries. — **Home:** core §3.5. ***Definition owed.***

*See also:* [signature](#signature), [validity](#validity), [target-matching](#target-matching)

<a id="verifyrequest"></a>
### `verify_request`

*(core)* The algorithm that checks an incoming request before it reaches a handler: member types, structure, the author's signature, deadline, capability chain, revocation, and that the capability's grantee is the author. Checks run in a fixed order so one bad request gets one code everywhere. — **Home:** core §5.2.

*See also:* [verification context](#verification-context), [verdict](#verdict)

<a id="version"></a>
### version

*Also:* version entry, version entity, revision entry, system/revision/entry, structural entry, snapshot-based versioning, version trie, sorted parents

1. *(EXTENSION-REVISION)* A `system/revision/entry` entity with exactly two fields: `root`, the hash of the trie capturing a prefix's state, and `parents`, the hashes of the versions it was made from, sorted by hash. It carries no prefix, author, time or message, so peers using the same hash format that reach the same state the same way produce the same version hash. — **Home:** REVISION §2.1.
   *Not to be confused with:* Not a git commit object: author, time and message are not part of it; if kept at all they are ordinary entities in the tree.

2. *(EXTENSION-REVISION)* In merge-strategy prose, also one side's entity at a path, as in 'keep the local version'. — **Home:** REVISION §2.3. ***Definition owed.***

*See also:* [prefix](#prefix), [root](#root), [merge](#merge), [head](#head), [branch](#branch), [tag](#tag), [orphan](#orphan), [snapshot](#snapshot)

<a id="version-configuration"></a>
### version configuration

*Also:* system/revision/config, revision config

*(EXTENSION-REVISION)* The per-prefix settings entity `system/revision/config`: the prefix, the `exclude` and `exclude_types` filters, `auto_version`, `merge_order` and `oscillation_depth`. It is written only through the `config` operation, which validates it. — **Home:** REVISION §2.4.

*See also:* [prefix](#prefix)

<a id="version-dag"></a>
### version DAG

*Also:* DAG, walk_history

*(EXTENSION-REVISION)* The directed acyclic graph formed by version entries pointing to their parents by hash. Each prefix has its own, reached from its head, branch, tag and remote-tracking pointers, and a version reachable from any of them must not be garbage collected. — **Home:** REVISION §1.2.

*See also:* [head](#head), [branch](#branch), [tag](#tag), [orphan](#orphan), [common ancestor](#common-ancestor)

<a id="version-transcription-operation"></a>
### version-transcription operation

*Also:* transcription, transcribe, version-transcription site, version-transcription invariants, head-write atomicity

*(EXTENSION-REVISION)* An operation that writes a version's bindings into the live tree: merge (three-way and fast-forward), checkout, cherry-pick and revert. Three invariants bind them: a live path may be removed only if the source version had it and the target deleted it by marker; every writer of a prefix's head coordinates by compare-and-swap or a shared lock; and oscillation is judged on full identity, root and parents. — **Home:** REVISION §4.4.4.
*Not to be confused with:* Not push, which transfers versions and entities but never writes bindings into the recipient's live tree.

*See also:* [source version / target version](#source-version-target-version), [orphan](#orphan), [oscillation](#oscillation), [deletion marker](#deletion-marker), [push](#push)

<a id="versioning-scope"></a>
### versioning scope

*Also:* own namespace, single foreign namespace, domain subtree, full tree, full-tree versioning, universal-tree versioning, per-peer-namespace versioning

*(EXTENSION-REVISION)* Which prefix of the universal namespace a peer versions — its own namespace, one foreign peer's namespace, a domain subtree, or the whole tree `/` — a choice that decides merge behaviour. Versioning per peer namespace is the recommended default. — **Home:** REVISION §8.7.1.

*See also:* [prefix](#prefix), [nested prefix](#nested-prefix)

<a id="view"></a>
### view

*Also:* request's view

*(core)* The request's view: what a request's entities are resolved through — the store plus what that request's `included` carries, for that dispatch only. A lookup that fails there is a refusal, never a fallback. — **Home:** core §6.5.

*See also:* [included](#included), [universal entity tree](#universal-entity-tree), [tree](#tree), [local view](#local-view), [view tree](#view-tree)

<a id="view-tree"></a>
### view tree

*(core)* A projection of the entity tree limited to what a capability allows, provided by the tree extension as one way to enforce path checks. — **Home:** core §6.7.
*Not to be confused with:* Not a database view or a UI view.

*See also:* [view](#view)

<a id="violation"></a>
### violation

*Also:* violation kind, violation kind mapping, system/type/violation

*(EXTENSION-TYPE)* One failed check in a validation result, naming the field, a kind and a reason. Its kind is `structural` (shape mismatch), `constraint` (a check ran and the value failed) or `unknown_constraint` (the check could not be evaluated). — **Home:** TYPE §8.5.
*Not to be confused with:* The violation `kind` is not a `properties.kind` discriminator.

*See also:* [unknown_constraint](#unknownconstraint)

<a id="virtual-node"></a>
### virtual node

*Also:* virtual_node, virtual intermediate node, resolve_three_way

*(EXTENSION-REVISION)* A trie node built in memory during a trie-aware merge to line up paths that the sides compressed differently. It has no canonical hash, so any comparison involving it must descend into its children. — **Home:** REVISION §5.5.

*See also:* [merge](#merge), [trie](#trie)

<a id="visited"></a>
### `visited`

*Also:* bounds.visited

1. *(core)* The `bounds` field appended to on each remote dispatch, used to detect a request revisiting a peer; under a strict policy a revisit fails `cycle_detected`. — **Home:** core §5.9. ***Definition owed.***

2. *(core)* A field of a request's bounds: the list appended on each remote dispatch, so a request that revisits a peer can be detected and, under a strict policy, refused `cycle_detected`. — **Home:** core §5.9. ***Definition owed.***

*See also:* [visited](#visited)

<a id="w-section"></a>
## W

<a id="walk"></a>
### walk

*Also:* walk contract, partial walk, walk-contract vectors, walk-from-signed-root

*(EXTENSION-TREE)* Traversing a trie from a root by decoding each node and fetching every child it declares, to enumerate, look up, diff or extract. Under the walk contract a declared child that cannot be fetched is the failure `incomplete_walk`, never a shorter answer, and a partial walk exists only on request over the walker's own store. — **Home:** TREE §3.8.
*Not to be confused with:* Not core 'chain walk' (traversing a capability's delegation chain).

*See also:* [incomplete_walk](#incompletewalk), [trust boundary](#trust-boundary), [not_found](#notfound), [published root](#published-root)

<a id="watchable-prefix"></a>
### watchable prefix

*Also:* browse session

*(EXTENSION-DISCOVERY)* The tree prefix `system/discovery/candidate/{backend}/` where a scan's browse session writes candidates as peers arrive and removes them as they leave, so live consumers can subscribe instead of polling. — **Home:** DISCOVERY §3.0.

*See also:* [scan (discovery)](#scan-discovery), [reap rule](#reap-rule), [candidate](#candidate)

<a id="webrtc-substrate"></a>
### WebRTC substrate

*Also:* webrtc/offer, webrtc/answer, webrtc/candidate, webrtc-sdp-ice/1

*(EXTENSION-SIGNALING)* The browser's peer-to-peer transport used as a punch substrate: the browser's own ICE stack punches, driven by this carrier, using signed webrtc offer, answer and candidate entities under the schema identifier webrtc-sdp-ice/1. — **Home:** SIGNALING §6.5.

*See also:* [glare](#glare), [offerer determination](#offerer-determination), [trickle ICE](#trickle-ice), [channel-identity binding](#channel-identity-binding), [session_id](#sessionid)

<a id="well-formed"></a>
### well-formed

*Also:* well-formed (CBOR)

*(CBOR)* Bytes that are valid CBOR as RFC 8949 §3 defines it. Well-formed but not canonical bytes are refused `non_canonical_ecf`; bytes that are not well-formed are refused `invalid_request`. — **Home:** CBOR §9.2.
*Not to be confused with:* Not 'valid against the type': well-formedness is only about CBOR syntax.

*See also:* [canonical](#canonical)

<a id="well-known-url"></a>
### well-known-url

*Also:* well_known_url

*(EXTENSION-REGISTRY)* A named but unbuilt backend kind and trust-anchor variant (`well_known_url:{domain}`) for names answered by a document at a well-known URL on a domain, resting on HTTPS PKI. It is name-transmitting, so it is reachable only through a scoped name. — **Home:** REGISTRY §2.4.

*See also:* [name-transmitting backend](#name-transmitting-backend), [trust anchor](#trust-anchor), [scoped name](#scoped-name)

<a id="whole-store"></a>
### whole-store

*(EXTENSION-NETWORK)* A serving scope that answers for any hash in the peer's store. It must be an explicit, documented, default-off opt-in, for a single trust domain only. — **Home:** NETWORK §6.5.6.

*See also:* [published-set](#published-set), [serve_scope](#servescope)

<a id="wielder"></a>
### wielder

*(core)* The identity that authors a request presenting a capability. The capability's leaf grantee must be the wielder. — **Home:** core §5.2.
*Not to be confused with:* Not the holder of a bearer token: possessing a capability does not let anyone else use it.

*See also:* [grantee](#grantee), [author](#author)

<a id="wire-frame"></a>
### wire frame

*(core)* The unit of the frame stream — a 4-byte big-endian length followed by that many bytes of CBOR, carrying one envelope. Frames travel inside the channel's DATA messages and may span several. — **Home:** core §1.6.
*Not to be confused with:* Not a link-layer or transport frame: the channel's own messages are separate, and a frame may span them.

*See also:* [frame](#frame)

<a id="wire-shape"></a>
### wire shape

*(NTS)* How a field's value appears on the wire, decided by its field-spec's `type_ref` — an embedded value or an entity. — **Home:** NTS §2.8.

<a id="wire-wrapper"></a>
### wire wrapper

*(core)* The frame's envelope map and each entity map directly in it. It is closed — exactly `root` and `included`, and `type`, `data`, `content_hash` — because no hash or signature covers it. — **Home:** core §3.1.
*Not to be confused with:* Not open like `data`: an unknown key in the wrapper is refused, not ignored.

<a id="wire-identity-surface"></a>
### wire/identity surface

*(core)* What a peer authors for one connection — envelope framing, capabilities minted for it, and signatures — all hashed under that connection's active format. — **Home:** core §4.5a.

<a id="withdraw-path"></a>
### withdraw path

*Also:* presence-backed advertisement, maintained presence

*(EXTENSION-NETWORK)* A way for a peer to retract an advertisement it signed. It is required when reachability rests on a maintained presence rather than a listening socket, so the advertisement does not outlive the intent behind it. — **Home:** NETWORK §6.5.1c. ***Definition owed.***

*See also:* [transport set](#transport-set), [negotiation](#negotiation)

<a id="withdrawal-form"></a>
### withdrawal form

*(core)* A policy entry with an empty grants list: it matches the peer and so suppresses the `default` fallback, but grants nothing. — **Home:** core §6.2.
*Not to be confused with:* Not revocation: it governs future grants; capabilities already delivered are withdrawn only by revoking them.

*See also:* [policy entry](#policy-entry), [trigger point](#trigger-point), [revocation](#revocation)

<a id="withheld-revocation"></a>
### withheld revocation

*Also:* withhold, permanently unrevokable, missing referent

*(EXTENSION-REGISTRY)* A revocation the party serving a registry's bytes does not serve. The consumer cannot detect it, because a withheld revocation and one never issued are byte-identical; the binding's ttl is the only bound, so a peer-issued binding with a null ttl would be permanently unrevokable. — **Home:** REGISTRY §6a.1a.

*See also:* [origin](#origin), [ttl](#ttl), [revocation](#revocation), [walk](#walk)

<a id="working-copy"></a>
### working copy

*Also:* working tree, working-copy switch, resolved-but-uncommitted

*(EXTENSION-REVISION)* Used for the live tree's current state under a prefix as distinct from its committed versions: changes such as resolved conflicts that no version records yet. Checkout with manual commits is described as switching the working tree to another version. — **Home:** REVISION §8.4. ***Definition owed.***
*Not to be confused with:* Not a filesystem working directory: filesystem integration is outside this extension.

*See also:* [live](#live), [head](#head), [checkout](#checkout), [resolve / resolution](#resolve-resolution)

<a id="wrapped-surface"></a>
### wrapped surface

*(EXTENSION-SIGNALING)* The signaling verbs offered through ordinary entity dispatch, an EXECUTE to system/signaling, admitted by the capability model. Browser peers use it. — **Home:** SIGNALING §2.2.

*See also:* [surface](#surface), [unwrapped surface](#unwrapped-surface), [admission](#admission)

<a id="write-amplification"></a>
### write amplification

*Also:* write-amplifying, amplification, fan-out

*(EXTENSION-NETWORK)* In this protocol: extra tree writes that carry no new information, each of which fans out to subscribers, revision and history. It is why status is written only on transitions and the session entity has no last-active field. — **Home:** NETWORK §6.6. ***Definition owed.***
*Not to be confused with:* Not storage-device or LSM write amplification.

*See also:* [transition-written](#transition-written), [system/peer/status](#system-peer-status)

<a id="write-authorization"></a>
### write authorization

*Also:* write authorization modes, caller-specified paths, handler-managed paths, autonomous writes

*(core)* Which capability authorizes a handler's tree access: the caller's (bounded by the handler's serve bound) for paths the caller chose; the handler's own grant for paths it manages itself; and the handler alone for writes with no external caller. — **Home:** core §6.8.

*See also:* [serve bound](#serve-bound)

<a id="write-ahead-processing"></a>
### write-ahead processing

*Also:* write-ahead entity, cleanup

*(EXTENSION-INBOX)* How the inbox handles a `receive`: store the message first, then try to advance a waiting continuation, and delete the stored copy only if that succeeds. A crash at any step leaves a consistent state. — **Home:** INBOX §1.1.

*See also:* [inbox](#inbox), [receive](#receive), [silent drop](#silent-drop), [continuation](#continuation)

<a id="writer-check"></a>
### writer check

*Also:* creator-authorization check, check_creator_authority

*(core)* The check that the writer of an entity which embeds a capability appears as a granter somewhere in that capability's chain; the chain need not root at the writer. — **Home:** core §5.5.

<a id="x-section"></a>
## X

<a id="x-entity-session"></a>
### X-Entity-Session

*(EXTENSION-NETWORK)* The HTTP header that carries one session across stateless POSTs on a live http transport. The server allocates its opaque value on the first POST without it, and the client echoes it from then on. — **Home:** NETWORK §6.5.2c.1.

*See also:* [session](#session), [transport profile](#transport-profile)

<a id="z-section"></a>
## Z

<a id="zero-hash"></a>
### zero hash

*(core)* The reserved all-zero hash value, which is never a valid content hash. In a conditional `put`, it means 'succeed only if the path is unbound'; it is never a well-formed grantee. — **Home:** core §3.9. ***Definition owed.***

*See also:* [system/hash](#system-hash), [put](#put)
