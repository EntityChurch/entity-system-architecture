# EXPLORATION — the raw material and the surface: Regime III has two faces, the deployed technology and what people already believe

**Kind:** exploration — a framing study. **Authority:** none; the specifications govern. It classifies and asks;
it rules on nothing.
**Date:** 2026-12-15.

**The pattern.** Several extensions here are **raw material**. The material is correct and general, and it is not
the thing a person recognizes:
- The **revision extension** is the content mathematics of version control. A *forge*, with pull requests, issues
  and reviews, is metadata and vocabulary around it, as a hosted forge is around git.
- **The feed convention** is the raw material of following and publishing. A *social network*, with profiles,
  galleries, albums and groups, is what a person would call the product.
- **The tree, the content store and the host file system** are raw material. A *folder* that syncs, with a trash
  and a list of what is shared with me, is the surface.
- **Peers, keys and hosts** are raw material. *My devices* is the surface, and it is not yet clear what a person
  thinks a device is.

**The question.** Between the raw material and the surface sits a translation, and two things outside this design
decide much of it. **Where is the clean line: what the surface may ask of the substrate, and what it must never bend
it into?**

---

## §1 Where this sits in the existing frame

`SYSTEM-ARCHITECTURE` §13.5a classifies a decision by what governs it:
- **Regime I**: mathematics; no freedom.
- **Regime II**: our design space.
- **Regime III**: accumulated technology. *"Not ours, and not optional. It can be placed and quarantined, not
  deleted."* Its standing rule: **Regime III complexity is kept out of Regime I and II structure**, by turning an
  external fact into data so it cannot become structure.

**This study's claim: Regime III has two faces, and the corpus has named only one.**

| face | what accumulated | examples at the surface | how it is placed today |
|---|---|---|---|
| **III-T: deployed technology** | protocols, formats and systems already in use | git and its hosting, ActivityPub and ForgeFed, POSIX file systems, Unicode normalization | **a written rule:** *adopt the convergent semantics, express them entity-native, justify each within our system* (`ANALYSIS-LANDSCAPE-COMPLETENESS-AND-ENTITY-NATIVE-TRANSLATION` §4). Placed by bridges (`EXTENSION-REVISION` §10), transport profiles as data, a host file system's name rules (`EXTENSION-HOST-FILESYSTEM` §8.5a) |
| **III-P: what people already believe** | the nouns and verbs a person brings: *file, folder, trash, device, pull request, fork, profile, album, unsend* | a window, a shell verb, an app's labels | **no rule.** Handled case by case. The translation principle covers borrowed standards, not a person's expectations |

Both faces have the same two properties: neither is ours to change, and neither may become structure. They differ in
how they fail. A III-T fact ignored makes a bridge lossy. **A III-P belief ignored makes a correct system unusable**,
and a III-P belief obeyed makes it wrong.

## §2 The instances

| family | raw material (I/II) | surface nouns | III-T it aligns with | the clash, and how it is placed |
|---|---|---|---|---|
| **forge** | REVISION; `APP-CONVENTION-REPOS` | repository, commit, branch, pull request, issue, review, fork, star | git; git hosting; ForgeFed (`EXPLORATION-THE-FORGE-VOCABULARY-READ-AT-SOURCE-…`) | *push into someone's repository*: there is no write into another peer's namespace, so a contribution is offered and the owner merges (REPOS §9.2) |
| **social** | `APP-CONVENTION-FEED` (entries, collections, mirrors); response edges | profile, post, timeline, follower, like, album, gallery, group | ActivityPub, AT Protocol, Nostr (`EXPLORATION-THE-PUBLIC-SOCIAL-STACK-THE-COMPLETE-MAP`) | *delete for everyone*: a holder set is unbounded, so a withdrawal unlists and cannot recall (register `SL-25`, `AT-29`) |
| **files** | TREE, CONTENT, `EXTENSION-HOST-FILESYSTEM`; `APP-CONVENTION-FILES` | file, folder, sync, trash, shared with me | POSIX; Unicode NFC; the platforms' trash conventions | *a missing file means it was deleted*: absence is never a deletion, and a deletion from elsewhere goes to a trash (`EXTENSION-HOST-FILESYSTEM` 0.4) |
| **devices** | `PROPOSAL-SYSTEM-DEVICE`; identity; peers | my phone, my laptop, this browser | Redfish, OpenTelemetry (`ANALYSIS-DEVICE-STANDARDS-ALIGNMENT-REDFISH-OTEL`) | **open.** A person thinks *"the browser I am using"*; the system shows *"a peer"*. One app-tier host showed a person an unnamed peer in place of their own browser, and the person could not tell which to admit |
| **builds and releases** | `PROPOSAL-SYSTEM-WORKLOAD-…`, `PROPOSAL-EXTENSION-PACKAGE` | build, CI run, release, download | Nix, OCI, hosted CI | *the build server*: a run is placed on a peer by the person's choice, not by a control plane |

**What the table shows.** In every family the clash comes in the same form: **the surface noun carries an assumption
of a shared mutable place, or of a central authority, that the substrate does not have.** Push, delete for everyone,
the build server, and the forge that hosts your issue all carry it. The resolution each time has been to keep the
noun and change what it rests on: an offer and a merge, an unlisting, a peer chosen by the person, an entry under its
author gathered by anyone. **That is the clean line, stated once: the surface keeps the person's noun, and the noun
is realized by substrate operations; where the noun's assumption contradicts an invariant, the assumption is what is
dropped, and the surface says so.**

## §3 How this relates to the composition ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0 walks **down**: for each step of a feature, find the operation it rests on;
design only at a hole. **This study is the same ladder walked from the top.** It asks which nouns a person brings and
which deployed systems they must map to, before the walk down begins.

The two directions meet at rung 4, *a record two hosts must agree on*. A surface noun that crosses a peer boundary
(a pull request, an album, a device record) is a protocol object and belongs in a convention. Its rendering is rung 6,
the host's choice. **Specifications name protocol objects, never a host's interface.** So the translation that is
specified is *noun → record → operations*, and the presentation is not.

## §4 What a family could keep: a translation table

A candidate practice, not a rule. Each family's map (`docs/maps/`) keeps one table:

| surface noun | the protocol object(s) | the III-T term it maps to | the assumption dropped, if any |
|---|---|---|---|

The table does three things:
1. It makes a bridge's mapping explicit before the bridge is written.
2. It names the nouns a convention owes before anyone files one, which is when REPOS §9.1 says to write them.
3. It records each dropped assumption once, so it is explained the same way in every surface.

## §5 Open questions

| # | question |
|---|---|
| Q1 | Is III-P a face of Regime III, or a property of Band D (*"taste, ecosystem and front-end reality dominate"*)? This study argues Regime III because the nouns cross peer boundaries, and Band D's rule (*"for the cross-impl contract only"*) leaves their meaning unowned |
| Q2 | **What counts as evidence for a III-P claim?** Three sources, by cost: a survey of the nouns deployed products use (measurable now); confusion observed at an app-tier host (reported as it happens); studies with people (a fact nobody holds yet) |
| Q3 | **What is a device, to a person?** Phone, laptop, *this browser*, a server they rent. And is a browser tab running a peer one device or a guest on one? `PROPOSAL-SYSTEM-DEVICE` models what a host can do; nothing models what a person means. A proposal giving one word per thing for *device*, *peer* and *host* is named in the corpus and unwritten: it is the developer-facing half of this question, and the person-facing half needs it first |
| Q4 | **Which conventions compose a full social surface** (profiles, albums, galleries, groups, messages), and which are missing? `SYNTHESIS-THE-L5-SOCIAL-PRIMITIVES-…` names one missing edge family; a gallery and an album are not yet placed |
| Q5 | Where does a translation table live: in the family's map, in each convention's *Terms* lines, or both? |
