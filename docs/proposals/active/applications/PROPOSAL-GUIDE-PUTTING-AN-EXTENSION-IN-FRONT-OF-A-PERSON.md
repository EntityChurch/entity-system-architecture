# PROPOSAL — a guide for the consumer: putting an extension in front of a person, and what a surface may and may not say

**Status:** SKELETON — 2026-11-06. **Co-authored with the first host building these surfaces.** The vocabulary and
the pinned column come from the conventions. The guidance in the free column is written from what hosts build, and
each section marked *owed* is filled from that building, not invented ahead of it.

**Proposes:** a new guide, `guides/GUIDE-EXTENSION-SURFACES.md` (`Kind`: `subject-guide`). The existing guides tell an
**implementer** how to build an extension (`GUIDE-EXTENSION-DEVELOPMENT`, `GUIDE-EXTENSION-BUILDER`), and the SDK
documents tell a programmer how to call one. **Nothing tells a consumer how to expose an extension to a person.**
That gap covers what the person is choosing, what a surface shows when the extension is absent, and what is safe
on by default.

**Rests on:** `PROPOSAL-APP-CONVENTION-FILES` F-10 (the test) · `PROPOSAL-APP-CONVENTION-APPLICATION` R15, R18
(sentences about publishers) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a (sentences about privacy) ·
`ENTITY-CORE-PROTOCOL` §4.4 (the handler-discovery floor) and §1.9.
**Kind**: proposal · **Authority**: non-binding until folded; the guide it proposes is informative except where it
quotes a convention's MUST · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: authors of hosts, launchers and file managers; anyone writing the words a person reads.
**Configuration space:** no change. A guide adds no choice.

---

## §1 The test — what is pinned, and what is the host's

**Ask: would two conformant hosts disagree observably?** That means across a peer boundary, across one person's two
devices, or in a sentence one party's surface says about another party. If yes, a convention pins it, and this
guide only quotes the pin. If the difference is visible only inside one host's own surface, it is the host's, and
this guide offers advice, never a rule.

| **pinned — quoted here, owned by a convention** | **the host's — advised here** |
|---|---|
| bytes, paths, record types, and any key a person's devices derive (an app's state key, a publisher's fingerprint) | layout, grouping, shelves, places, icons |
| what a refusal means: a refused write is not a delete; an unreadable disk is not an empty one | how much is automatic and how much is asked; whether consent comes at grant or at first use |
| what a grant reaches | which defaults exist, other than security defaults |
| **every sentence about another party**, which must be true of that party (§3) | wording that makes no claim about anyone |
| security floors: what runs code, what reaches the network, what may be called private | how hands-on a host is: whether it exposes a repository to manage, or only *track changes*, or neither |

**The consequence for interoperation:** hosts written in different languages, with different interfaces, interoperate
if they share the left column. Nothing in the right column has to match.

## §2 The five questions a consumer asks

| question | the answer that exists | state |
|---|---|---|
| **What is a person choosing when an extension is turned on?** | **Composition is the deployment's**: which extensions a peer installs is configured through the SDK, and most peers install most of them. **What a person chooses is a use of one, over their own state**. History on a folder is a config entity naming that folder's prefix. Sharing a folder is a grant | lean |
| **What does a surface show when the extension is absent on this peer?** | The discovery floor is a SHOULD, so a deployment may narrow what a caller can list. A listing that omits an extension is therefore not evidence it is absent. **[MUST]** A surface says *not available to you on this peer*, and **never** *not installed* from an absence | ruled |
| **What does it show when two peers in one session differ?** | Nothing requires two peers, even two of one person's, to have one composition, so a surface must handle a difference. A feature that needs both ends says **which end** lacks it, in §1's honest sentence | ruled (the requirement); *owed* (the patterns) |
| **Which extension state is the person's, and which the deployer's?** | A config entity that names a prefix of the person's, such as a folder's history config, records **the person's choice**. A host does not change it without the person's act. The deployer decides whether the extension exists at all | lean |
| **What is safe on by default?** | A default that changes **what leaves the device** (a share, a publication, a reach grant) is asked. History over the person's files is safe on by default **only once a retained version keeps its bytes** (`EXTENSION-REVISION` 3.17 H-1) and the person can see what it costs | lean |

## §3 Sentences about another party — the catalog

Each is a pin, quoted from its owner. **A host may word around it, and may not say less or other than it.**

| situation | the sentence's content | never | owner |
|---|---|---|---|
| an extension or operation not in a peer's listing | *not available to you on this peer* | *not installed*, *not supported* | `ENTITY-CORE-PROTOCOL` §4.4 (the floor is a SHOULD) |
| two publishers' releases with one payload hash | *the same code, from two publishers*, with where their requests differ | *the same app*; merged, deduplicated or hidden | `APP-CONVENTION-APPLICATION` R18 |
| two publishers shown with one name | told apart by the person's name for one, or by its 64-bit fingerprint | a shorter fingerprint, or one derived another way | `APP-CONVENTION-APPLICATION` R15 |
| a `publisher_name` | the publisher's claim | *verified* | `APP-CONVENTION-APPLICATION` R15 |
| an app saved | saved **in the person's files** on this peer | *saved to your disk* or *synced*, about a disk or a device the app cannot see | `DOMAIN-LOCAL-FILES` v1.6 §8 |
| a write the disk refused | pending, with the reason | deleted, or silently dropped | `DOMAIN-LOCAL-FILES` v1.6 §8 |
| a file whose blob a broad grant or a publication reaches | not private | *private* | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a |
| removing an app | the person's files stay; saves go only if the person is told | *removes everything* | `APP-CONVENTION-APPLICATION` R8 |
| deleting a person's file | unbound here; copies others received are theirs | *erased* | `APP-CONVENTION-FEED` §7.5 |

## §4 One product at the wire, several at the surface — history as the worked example

*Undo*, a *timeline*, *track changes*, a *version browser* and *manage a repository* are **one** version DAG
(`EXTENSION-REVISION`), presented five ways. The wire has one product. **Which surfaces a host offers, in what order,
and behind which affordance, is the host's.** A host that offers only *track changes* is not a partial
implementation, and a conformance profile does not distinguish the five.

*Owed, from building:* what each surface reads, the cost a person must be able to see before turning history on, and
what a surface shows at a shallow boundary (a version whose ancestors this peer no longer keeps).

## §5 Sections owed — written from what hosts build

- **Consent:** at grant, or at first use; what a person can revoke, and where they see it in one place.
- **A capability surface:** the standing grants an app holds (slots, *open with*, reach), listed so a person can see
  and revoke them.
- **The person's files across devices:** what a surface shows for a folder held on two devices, one with a disk.
- **Absence and difference patterns:** §2's third row, from a host whose two builds differ.
