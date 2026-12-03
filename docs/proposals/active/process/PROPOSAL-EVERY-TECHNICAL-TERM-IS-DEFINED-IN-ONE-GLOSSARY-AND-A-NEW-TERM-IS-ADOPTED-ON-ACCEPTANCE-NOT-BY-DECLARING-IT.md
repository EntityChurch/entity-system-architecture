# PROPOSAL — `specs/GLOSSARY.md`: every technical term is defined in one glossary, and a new term is adopted on acceptance, not by declaring it

**Status:** DRAFT 2 — 2026-11-14. DRAFT 1 proposed two glossaries, one per specification; DRAFT 2 makes it **one
glossary, its own document**, with a word's meanings numbered as a dictionary numbers them, and builds the triage and the first
entries together. A first pass is under construction at `glossary/GLOSSARY.md`; it is not yet published.
**Proposes:** one glossary document, `glossary/GLOSSARY.md`, separate from every specification and cited by them; a
*New vocabulary* section in every proposal; and a change to how the vocabulary check counts a term as defined.
**Tier:** process.
**Requirement:** every technical term used in the core protocol, the extensions, the SDK documents and the guides is
defined in one place a user, a developer or an implementer can look up. Where our meaning differs from what a reader
would assume, the entry says so.
**Why:** neither the core specification nor this corpus has a glossary; the only *Terminology* headings are local to
two guides. Terms such as *armed*, *standing capability*, *serve bound*, *row 1* and *principal* are used in normative
text and defined only in passing, or not at all. Recent drafts introduced new terms and satisfied the vocabulary
check by declaring them inside the draft, so a reader could not tell a new concept from an established one.

## §1 What gets built

**One glossary, `glossary/GLOSSARY.md`, a document of its own.** It is not part of any specification: the core
protocol, the native type system, the encoding, the channel documents, the extensions, the SDK documents, the
application conventions and the guides each **cite** it, and none of them carries a copy. One document, because a word
means one thing across all of them or its entry says how its meanings differ, and that cannot be checked across two
files that never meet.

**A word with several meanings is one entry with the meanings numbered**, as in a dictionary: each numbered meaning
has its own home and tier. Splitting a meaning off under a new word is decided **case by case**, and a new word comes in as any new
term does (§3).

## §2 One entry

| field | content |
|---|---|
| **term** | the word or phrase, with accepted variants (*arm / armed*) |
| **means** | one or two plain sentences, using no undefined word |
| **home** | the section that states the rule, e.g. core §5.5 |
| **not to be confused with** | where the ordinary or industry meaning differs (*root* is not a superuser; *child* is a token, not a process) |
| **numbered meanings** | when the word has more than one meaning, each is numbered and carries its own *means*, *home*, *tier* and *status* |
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

1. **Inventory:** extract every candidate term from the published text, and every term a proposal declares.
2. **Triage and first entries together.** Whether a word earns an entry, folds into another, or is left out cannot be
   judged without first stating what it means; so each word is triaged by writing its entry from its home section.
   Every entry rests on a quoted sentence of landed text; where none states the meaning, that meaning is marked *owed* and
   describes usage only. The triage record (what was kept, folded and left out, and why) is reviewed with the entries.
3. **Order:** the core first; then the extensions in active use — tree, inbox, continuation, subscription, content,
   compute, and those the application tier depends on; then the rest, the SDK documents and the guides.
4. **Then the check:** a published term with no entry fails.

## §5 What it does not do

- It changes no rule. An entry that would change what a term means is a proposal against the term's home section.
- It renames nothing on its own.

## New vocabulary

None. *Glossary* and *entry* are used in their ordinary sense.
