# PROPOSAL — `specs/GLOSSARY.md`: every technical term is defined in one glossary, and a new term is adopted on acceptance, not by declaring it

**Status:** DRAFT 1 — 2026-11-14. For review. Nothing is built or changed by this draft.
**Proposes:** a new `specs/GLOSSARY.md` in this corpus and in the core specification's repository; a *New vocabulary*
section in every proposal; and a change to how the vocabulary check counts a term as defined.
**Tier:** process.
**Requirement:** every technical term used in the core protocol, the extensions, the SDK documents and the guides is
defined in one place a user, a developer or an implementer can look up. Where our meaning differs from what a reader
would assume, the entry says so.
**Why:** neither the core specification nor this corpus has a glossary; the only *Terminology* headings are local to
two guides. Terms such as *armed*, *standing capability*, *serve bound*, *row 1* and *principal* are used in normative
text and defined only in passing, or not at all. Recent drafts introduced new terms and satisfied the vocabulary
check by declaring them inside the draft, so a reader could not tell a new concept from an established one.

## §1 What gets built

Two glossaries in the same format, one per published specification, because each is published on its own:

| file | covers |
|---|---|
| the core specification's `specs/GLOSSARY.md` | every term the core protocol and the native type system use |
| this corpus's `specs/GLOSSARY.md` | every term the extensions, SDK documents, application conventions and guides use. A core term is **listed with a pointer** to the core glossary, never redefined |

## §2 One entry

| field | content |
|---|---|
| **term** | the word or phrase, with accepted variants (*arm / armed*) |
| **means** | one or two plain sentences, using no undefined word |
| **home** | the section that states the rule, e.g. core §5.5 |
| **not to be confused with** | where the ordinary or industry meaning differs (*root* is not a superuser; *child* is a token, not a process) |
| **tier** | core · extension (which) · SDK · application convention · guide only |
| **status** | defined in its home · used but not defined in its home (owed a definition) · retired (with what replaced it) |

## §3 How a term gets in

1. **A term used in published text without an entry is a defect**, owed a definition in its home section and an
   entry.
2. **A proposal that introduces a term lists it under *New vocabulary*, at the top**, with the entry it would add and
   why no existing term serves.
3. **A new term is adopted when the proposal introducing it is accepted.** A declaration inside a draft adopts
   nothing. The vocabulary check reads the glossary as the set of defined terms, and reports a draft's new terms as
   *awaiting acceptance*, never as clean.
4. **A retired term stays in the glossary**, marked retired, so older text can still be read.

## §4 How it is built

1. **Inventory:** extract every candidate term from the published text of both specifications, and every term a
   proposal declares.
2. **Triage before writing:** keep and define, merge with another term, or retire. The list is accepted before entries
   are written, because choosing the system's words is a design decision.
3. **Write the entries**, core first.
4. **Then the check:** a published term with no entry fails.

## §5 What it does not do

- It changes no rule. An entry that would change what a term means is a proposal against the term's home section.
- It renames nothing on its own.

## New vocabulary

None. *Glossary* and *entry* are used in their ordinary sense.
