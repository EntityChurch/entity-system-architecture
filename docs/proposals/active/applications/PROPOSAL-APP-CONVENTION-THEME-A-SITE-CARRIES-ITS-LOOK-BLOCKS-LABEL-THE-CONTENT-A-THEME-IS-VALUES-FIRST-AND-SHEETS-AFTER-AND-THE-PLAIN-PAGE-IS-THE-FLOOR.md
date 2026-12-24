# PROPOSAL — `APP-CONVENTION-THEME`, and a site that carries its look: blocks label the content, a theme is values first and sheets after, and the plain page is the floor

**Status:** **Amendment 3 — 2026-12-20 (§13): a look the reader chose may be a whole theme, read as a site's own is; the draft names no text form, and a record's is diagnostic notation.** **Amendment 2 — 2026-12-20 (§12): the frame is two things, the site's navigation and the renderer's own controls; values may reach the first, and the second only as §5.3 allows; the sheet reaches neither (open item 4 closed); open item 3 has its first renderer's evidence.** **Amendment 1 — 2026-12-18 (§11): a family name has a form; the generic position takes the system fonts; a `text/css` sheet sits over the user agent's defaults alone, with the theme's values a layer beneath every sheet; twelve findings of the first build are open item 8, and its intensity evidence is in item 2.** · DRAFT 1 — 2026-12-18. **A prototype specification: build against it.** Every renderer reads it at the
depth it can reach, and what building it finds comes back as amendments.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever writes a site's pages or its theme; whoever renders a site (a web client, a static export, a
desktop panel with native controls, a game-engine front-end, a terminal); whoever publishes a set of themes for
others to take.
**Tier:** applications, an L5 convention. **One new record (`app/theme`), two new manifest fields, one container
directive, and no operation.**

**Proposes:**
- a new `specs/applications/APP-CONVENTION-THEME.md` (§3 – §5 of this draft);
- an amendment to `APP-CONVENTION-SEMANTIC-CONTENT-SITE` (*SITE*): the container directive §3.2 names as its post-v1
  extension (§2), the manifest's `theme` and `blocks` fields (§6), and §7's tier table (§1).

**Rests on:** SITE §3.1, §3.2, §4, §6, §7, §8 · `APP-CONVENTION-EMBED` (*EMBED*) §5.3 (renderer capabilities and
rendition selection), §6 (the fallback ladder), §8 item 5 (declarative, not code) · `APP-CONVENTION-REFERENCE` §3.4 ·
`ENTITY-CORE-PROTOCOL` §1.4, §1.7 (a tree binds a path to a hash; the content store holds a hash once).
**Terms:** block — a run of a page's content that the author labels with a name, for presentation only (§2)
**Terms:** block definition — a site's statement of what a block name holds and which name it extends (§2.4)
**Terms:** theme — an `app/theme` record: theme values, per-scheme and per-block overrides, and ranked sheets (§3)
**Terms:** theme value — one named, typed, format-neutral setting of a theme: a colour, a font list, a number, a length (§3.2)
**Terms:** sheet — a format-labelled `app/site-asset` a theme ranks, applied only by a renderer that reads its format and can confine it (§4)
**Configuration space:**
- **Added:** a site's author chooses the site's theme, its block definitions, and which blocks a page uses. A theme's
  author chooses its values, overrides and sheets. A renderer chooses which sheet formats it applies (it declares
  them, EMBED §5.3) and whether it lets a site's values reach its own surfaces. The reader chooses whether a site's
  theme applies at all, and what replaces it.
- **Unchanged:** SITE §7's floor; a page's base format (SITE §3.1).

**Why "theme value" and not "token".** The design-tool literature calls a named theme setting a *design token*. In
this corpus *token* is the capability token, everywhere, and a reader who meets *token* in a theme will read
authority into it. A new word costs less than that misreading.

**Intake.** Four builds and two studies, read for this draft:
- a site-look prototype that renders a real site's real page plans in eight styles at three intensities, from one
  markdown source per page, with fenced blocks and a plain view beside every cell, and its research note placing
  thirty named styles on seven primitives (colour, type, space, form, depth, ornament, motion);
- a web client that binds a site's manifest `theme` to one of its registered colour palettes, applies it only to the
  site's own container, lets the reader's choice win, and refuses site-supplied CSS until something defines where
  it may apply;
- a desktop renderer that draws pages into native controls and will never run CSS;
- a game-engine front-end that keeps its theme as an entity in the tree and builds its engine's theme resource from
  it;
- a publishing pipeline that renders one theme dictionary into both a typeset book's theme and a web stylesheet;
- an early design study of entity hypertext, which proposed a *style entity* (selectors over typed nodes) and, more
  radically, styling as a transform handler.

The convergent finding: **the part of a look that every renderer can use is a small set of typed values; the part
only a web renderer can use is a stylesheet; and the page must read with neither.** Six of the prototype's seven
primitives are expressible as typed values. Ornament (texture, pattern, illustration, backdrop) is not, and lives in
a sheet.

---

## §0 The ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, walked for each thing a themed site needs:

| a themed site… | rests on | rung |
|---|---|---|
| stores its theme, its sheets, its fonts and images | SITE §4 `app/site-asset`; core tree and content store | 1 — nothing built |
| names its theme from its manifest | `APP-CONVENTION-REFERENCE` §3.4, the resolution every link in a site already uses | 2 — composed |
| ships its theme with the site, closure-complete | SITE §6 (the bundle), §6.1 (canonical chunking) | 2 — composed |
| takes a theme someone else published | binding the same content under its own site: a tree binds a path to a hash, and the content store holds a hash once, so an identical theme costs one binding and no bytes (core §1.4, §1.7) | 2 — composed |
| picks one of several sheets, by what the renderer can read | EMBED §5.3's rendition selection, over the renderer's declared `media_types` | 2 — composed |
| reads with no theme and no block support | SITE §7's floor; EMBED §6's ladder, whose rule *never dump source as visible text* this draft applies to fences | 2 — composed |
| makes each domain look like itself | a domain is mapped to a site by its host; the site names its theme. Nothing further | 2 — composed |
| shows the reader's choice over the site's | the renderer's own surface | 6 — the host's choice, bounded by §5.3's `[MUST]` |
| **labels a run of content for presentation** | **nothing: SITE §3.2 reserves the container form and does not define it** | **7 — a hole (§2)** |
| **says what a look is, in a form every renderer can read** | **nothing** | **7 — a hole (§3)** |
| **gives a stylesheet a document to address, the same in every web renderer** | **nothing** | **7 — a hole (§4.3)** |

Design happens at the three holes and nowhere else.

---

## §1 Four layers, each optional, each degrading to the one below

| layer | set by | read by | a renderer without it shows |
|---|---|---|---|
| **the page** (SITE §3.1) | the page's author | every renderer | — this is SITE §7's floor |
| **blocks** (§2) | the page's author; the site's block definitions | a renderer that lays blocks out | the contents, fences dropped |
| **theme values** (§3) | the theme's author | every renderer that colours or sets type, native ones included | its own default look |
| **a sheet** (§4) | the theme's author | a renderer that reads the sheet's format and can confine it | the theme values alone |

**[MUST]** Each layer is optional and none is assumed: a renderer reaches the layers it can, in this order, and
**a page MUST read at the floor**, with fences dropped and no theme applied. A page whose meaning depends on its
blocks or its theme is not conformant authoring. **The reader's choice outranks every layer above the page**
(§5.3).

SITE §7's tier table gains the rows below its *Floor* row: *+blocks* (a renderer that lays blocks out), *+theme
values* (any renderer that sets colour or type), *+sheet* (a renderer that applies a sheet format, §4). Each adds;
none is assumed.

---

## §2 Blocks — the container directive (SITE §3.3, new) `[MUST]`

SITE §3.2 owns the directive grammar and names *"a container/inline-flow directive"* as its post-v1 extension. This
is the container half. **There is no inline form**; §6 item 5.

### 2.1 Grammar

```abnf
open-fence   = 3*":" *WSP block-name *WSP *":" *WSP
close-fence  = 3*":" *WSP
block-name   = %x61-7A *(%x61-7A / DIGIT / "-")        ; kebab, at most 64 characters
```

A page body in base format `markdown` is read for fences before it is read as CommonMark:

1. **A fence is a whole line**, at the page's top level: not inside a fenced or indented code block, a list item or a
   block quote. A line that would be a fence inside one of those is that construct's content.
2. **An open fence opens a block** named `block-name`. Trailing colons on an open fence are ignored.
3. **A close fence closes the innermost open block whose open fence has no more colons than it.** So an author nests
   by giving the outer block the longer fence (`::::outer` … `:::inner` … `:::` … `::::`), and equal fences nest in
   order. A close fence that closes nothing is dropped.
4. **A block still open at the end of the body ends there.**
5. **A fence ends the paragraph, list or other block before it**, as a fenced code block does. The content between
   two fences is read as base-format content on its own, so a list either side of a fence is two lists.
6. **A block name is not a leaf directive's name.** `embed` is reserved, and so is every name SITE §3.2 or a later
   amendment gives a leaf directive.

A page whose base format is `html` has no fences; §6 item 6.

### 2.2 What a block is

**Presentation, not structure.** A block lowers to no payload, names no entity and adds no meaning a reader needs
(§1). It labels a run of ordinary content so that a theme can lay it out: a run of cards, a band, a set of steps.
Unlike `::embed`, which is the serialization of a child reference (SITE §3.2), a block has no lowering. A conformant
editor keeps fences exactly as written.

### 2.3 The floor reading `[MUST]`

A renderer that lays out no blocks **MUST** drop every fence line and render what is between them, applying rule 5.
**It MUST NOT show a fence as text.** This is EMBED §6's rule for raw content applied to fences: a renderer either
uses the markup or drops it, and never shows its source.

### 2.4 Block names are the author's, and a site may define them `[MUST]` where defined

**Block names are open.** The convention defines the grammar and the floor reading, not a vocabulary. A page may use
any name. A guide may recommend a common set (`hero`, `features`, `steps`, `gallery`, `callout` …), and themes that
style a common set suit more sites, but no name is normative.

**A site MAY define its blocks** in its manifest (§6):

```cddl
block-def = {
  ? summary: tstr,          ; what the block holds, for an author or an editor
  ? extends: block-name,    ; the name a renderer falls back to when a theme does not style this one
}
```

**[MUST]** A renderer resolves a block's presentation by walking its name, then each `extends` in turn, and uses the
first name the theme styles (§3.4, §4.3). It stops at a name with no definition, at a name already seen (a cycle), or
after eight steps. If no name on the walk is styled, the block's contents get the theme's ordinary presentation. A
name with no definition is still a valid block: its walk is that one name.

`extends` is what lets a site invent blocks and still take any theme: a site's `pricing` that extends `features` is
laid out as `features` by a theme that has never heard of `pricing`.

---

## §3 The theme (`APP-CONVENTION-THEME`) `[MUST]`

### 3.1 The record

```cddl
theme = {                                     ; type = app/theme
  title:    tstr,                             ; a human name
  ? values:  theme-values,                    ; §3.2 — every renderer that sets colour or type reads these
  ? schemes: { ? light: theme-values, ? dark: theme-values },   ; §3.3
  ? default_scheme: "light" / "dark",
  ? blocks:  { * block-name => theme-values },                  ; §3.4
  ? sheets:  [* sheet-ref],                   ; §4 — ranked, the first most preferred
}
theme-values = { * value-name => theme-value }
value-name   = tstr                           ; snake_case
theme-value  = tstr / number / [+ tstr]       ; the forms of §3.2
sheet-ref    = { media_type: tstr, ref: link-ref }              ; ref names an app/site-asset (SITE §4)
```

A theme holds **no page content and no reference outside the site that binds it** (§6.2). A theme is a record, and a
record is data. EMBED §8 item 5's rule (*declarative, not code*) holds: no field of a theme is evaluated.

### 3.2 Theme values

**Each value has a form, and a value that does not match its form is ignored**, with the renderer's own value used
in its place. The form is what makes a value safe to hand to any renderer: a colour cannot carry `url(…)`, and a
renderer never has to parse a stylesheet language to read one.

| form | matches | example |
|---|---|---|
| `color` | `#rrggbb` or `#rrggbbaa`, sRGB, hex | `"#1a1a2e"` |
| `font` | an array of family names, the last one of `serif`, `sans-serif`, `monospace` | `["Iowan Old Style", "Georgia", "serif"]` |
| `number` | a number | `1.25` |
| `length` | a decimal number and a unit: `px` (a reference pixel) or `em` (a multiple of the body text's size) | `"14px"`, `"38em"` |

**The core names.** A theme MAY set any of them; a renderer reads the ones it has a place for.

| name | form | what it sets |
|---|---|---|
| `background` | color | the page's ground |
| `surface` | color | a raised or contained region (a card, a panel, a code block) |
| `text` | color | body text |
| `text_muted` | color | secondary text: captions, metadata |
| `border` | color | rules and edges |
| `accent` | color | the one colour that marks emphasis, links, primary actions |
| `on_accent` | color | text set on `accent` |
| `link` | color | a link, where it differs from `accent` |
| `font_body` | font | body text |
| `font_heading` | font | headings |
| `font_mono` | font | code |
| `type_scale` | number | the ratio between successive heading sizes, at least 1 |
| `line_height` | number | body line height, as a multiple of the text size |
| `measure` | length | the longest line of body text |
| `radius` | length | the corner radius of a contained region |
| `space` | length | the base unit of spacing |

**[MUST]** A name not in this table is the theme's own. It MUST be `snake_case`, and a renderer that does not know it
ignores it. Its form is read from its value, and a value matching no form is ignored. *This is how a theme carries
more than the core: a sheet (§4.3) sees every value, so a theme's own names reach its own sheet.*

**[MUST]** `text` against `background`, and `text` against `surface`, has a contrast ratio of at least 4.5:1, by the
relative-luminance definition of contrast used in web accessibility practice. A theme that falls short is not
conformant. **A renderer MAY decline the values of a theme that falls short** and use its own. This is mechanical:
both colours are in the record.

### 3.3 Schemes

A theme MAY give a light and a dark set. A renderer applies `values`, then the set for the scheme in force, over it.
The scheme in force is the reader's preference where the renderer has one, else `default_scheme`, else the theme's
`values` alone.

### 3.4 Per-block values — the format-neutral association of a block with a look

`blocks` maps a block name to values that apply inside that block, over the scheme's: `{ "hero": { "background":
"#000", "text": "#fff" } }`. **This is the association of blocks with a theme, in a form every renderer can read.** A
desktop renderer that lays out a `hero` with native controls reads the same two colours a web renderer does. A
block's walk (§2.4) applies here: a `pricing` that extends `features` takes `features`' values when the theme gives
`pricing` none.

**A theme styles a name** when `blocks` has an entry for it, or when its applied sheet addresses it (§4.3).

---

## §4 Sheets — more than one kind, CSS the first `[MUST]`

### 4.1 Selection

A theme ranks its sheets. **A renderer applies at most one: the first whose `media_type` it declares among the
`media_types` it presents (EMBED §5.3), and can confine (§4.2).** This is EMBED §5.3's rendition selection, read over
sheets. If no sheet qualifies, the renderer applies the theme values alone. A theme with no sheets is complete.

**`text/css` is the first sheet format.** Others are open: a renderer declares the formats it reads, and a theme may
carry a sheet for each. A format-neutral rule form, which would let a renderer with native controls apply more than
values, is §7 item 1.

### 4.2 What a sheet may reach `[MUST]`

- **Only the site's own page document.** Never the renderer's own surfaces, never another site, never the frame a
  renderer draws around the page.
- **Only the site's own assets.** Any resource a sheet loads (a font, an image) is an `app/site-asset` of the same
  site, resolved per `APP-CONVENTION-REFERENCE` §3.4 within it. Nothing else is fetched. For `text/css`: `@import`
  and `url()` resolve only to the site's assets, and a construct that loads anything else, or runs anything, is not
  applied.
- **A renderer that cannot confine a format this way MUST NOT apply sheets of that format.** It does not declare the
  format, and the theme values still apply. Refusing CSS outright is conformant.

**Gate G3 — sheet confinement** joins SITE §8: before a web renderer declares `text/css`, its confinement is audited
against the three bullets above. Owners: each web renderer that declares the format, and arch review. Like G2, it
gates the format, not the floor.

### 4.3 The document a `text/css` sheet addresses `[MUST]`

A sheet written once has to work in every web renderer, so the document it styles is fixed:

1. **The page body is rendered to HTML as CommonMark's reference rendering renders it** (GFM tables included).
2. **A block is a `div` whose `class` is the block's name followed by each name of its walk (§2.4), in order**:
   `::: pricing`, extending `features`, is `<div class="pricing features">`. A sheet that styles `features` styles
   `pricing` too, with no rule of its own. Nothing else in the page body carries a `class`, apart from the classes
   the reference rendering itself writes (a fenced code block's `language-` class).
3. **The page is its own document.** `html`, `body` and `:root` select the page and nothing outside it, and the page
   body is the content of a `main` element in `body`. A renderer that shows the page inside a larger document (a
   frame, a shadow root) makes those selectors mean the page.
4. **The theme values are set as custom properties on the page's root**, named `--` followed by the value's name
   with `_` written as `-` (`text_muted` is `--text-muted`). Per-block values are set on each block's `div`. The
   renderer writes them; the sheet reads them.

### 4.4 Reading rules, for every sheet `[MUST]`

- **Nothing moves or rearranges because the reader scrolls.**
- **The reader's reduced-motion preference is honoured**: no animation or transition runs under it.
- A sheet's ornament (a backdrop, a texture, an illustration) never sits behind running body text in a way that
  lowers §3.2's contrast.

---

## §5 Where a theme applies, and who decides

### 5.1 A site's theme is the site's look

A site's theme applies to that site's pages. Its values MAY also colour the frame a renderer draws around the site's
pages (the site's navigation, its title), since those show this site. The sheet never does (§4.2).

### 5.2 A static export carries the theme

A site exported to the web is exported with its theme: the values, and the `text/css` sheet if there is one. **What
an export carries is the site's theme, never the exporting reader's choice**, which belongs to that reader.

### 5.3 The reader decides `[MUST]`

**A choice the reader has made outranks the site's theme.** A reader may choose that no site's theme applies, or a
particular look for every site, or the site's own, and a renderer that offers a choice honours it. How a renderer
offers it is the renderer's own. A renderer MAY let a site's values reach its own surfaces (its toolbar, its address
bar) while the reader has chosen the site's look, so that a domain looks like one product from edge to edge; whether
it does is its choice.

### 5.4 A domain looks like itself

Nothing is designed for this, and that is the point: a domain is mapped to a site by whoever hosts it, the site names
its theme, and every renderer that reaches §3 shows that site in that theme. A publisher with several domains gives
each site its own theme, and a reader can tell at a glance which one they are on.

---

## §6 The SITE amendment `[MUST]`

### 6.1 The manifest

```cddl
site-manifest = {                            ; type = app/site-manifest — SITE §4, two fields added
  site_id:    tstr,
  title:      tstr,
  ? nav:      [* nav-node],
  ? theme:    link-ref,                       ; an app/theme within this site (6.2)
  ? blocks:   { * block-name => block-def },  ; §2.4
  ? params:   { * tstr => any },
}
```

**[MUST]** `theme` is the one place a site names its look. A renderer does not read a theme from `params`. A site
with no `theme` is shown in the renderer's own look, which is a valid site.

### 6.2 A theme is part of the site

**[MUST]** `theme` resolves per `APP-CONVENTION-REFERENCE` §3.4 to an `app/theme` **inside the site's own
subgraph**, and each of its sheets, and everything a sheet loads, is an `app/site-asset` inside the same subgraph. A
`theme` or a sheet that resolves outside the site is ignored, and the site is shown in the renderer's own look.

So a site's theme is in its closure (SITE §6), verifies with its root (SITE §2), and travels in its bundle (SITE
§6.0). **Taking a published theme is binding it into the site.** The theme record and its assets are bound under the
site's subgraph. Their hashes are the publisher's hashes, so a peer already holding them stores nothing new, and a
theme a hundred sites take is held once (core §1.4, §1.7). A set of themes published for others is simply a site
whose subgraph holds them.

### 6.3 §10

The container directive leaves §10's deferred list. The inline-flow directive stays on it.

---

## §7 Open

| # | question | where it is answered |
|---|---|---|
| 1 | **A format-neutral rule form** (selectors over block names and CommonMark element kinds, declarations in §3.2's forms), so that a renderer with native controls can apply more than values. The early design study's style entity is its shape; a publishing pipeline already renders one theme dictionary into two formats | a later sheet format, designed when a second renderer wants more than §3.4 gives |
| 2 | **Intensity.** The prototype found that a calmer reading is a move on every ordered dimension (more space, less containment, a flatter type scale, fewer colours, then fewer effects) holding the style's signature, not a second theme. In CSS it builds this as a level the renderer sets on the page root, a rule layer shared by every style, and a *signature* layer each style declares, which no level removes. Open: whether the level is part of §4.3's document, whether a theme declares calmer value sets as it declares schemes, and what the signature is outside CSS **The first build's evidence (§11.4):** it splits in two. A values half is portable (a level is a set of moves on ordered values: space, type scale, line height, page width) and a CSS half is not (effects, cards to rows, one accent); a signature outside CSS can be the value names no level moves; the level sits as an attribute on the page root, which §4.3 has no place for. Who picks the level (site, reader, both), and levels as value sets like schemes, are untried. **Held open at the owner's word** | the prototype, then a web renderer |
| 3 | **The core value set.** §3.2's sixteen names are a first cut. They converge against a web client's palette families, a desktop renderer's brushes and a game engine's theme resource | the first three renderers that build §3 |
| 4 | **The frame.** §5.1 lets values colour the frame. Whether a sheet may style the site's own navigation, which a renderer draws, through a fixed projection like §4.3's | ✅ **closed, §12.2**: the sheet stays in the page |
| 5 | **Blocks inside list items and block quotes; attributes on a block** (a column count, an anchor id) | after the top-level form is built twice |
| 6 | **`html` pages**: whether a theme's values and sheet apply to an `html` page, under G2 | G2's audit |
| 7 | **A page choosing its scheme or its blocks' look** from its frontmatter | after §3.3 is built |
| 8 | **The first build's other findings**, each with the build's suggestion (§11.4): F1 lookalike fences (`::: Hero`, `::: {.x}`) and F2 a close that skips an open block, both for TH-1 · F3 in-page anchors (heading ids, or item 5's `id`) · F4 `text_strong` · F5 `text_size` · F6 a page width · F9 contrast of an alpha colour (composite over `background`) · F10 the contrast MUST over each block's resolved values · F12 the frame (evidence for item 4) · F14 a landing page and a reading page (near item 7) · F15 MUST-ignore unknown fields in the record · F16 no figure in CommonMark · F17 the values layer's name: §11.3 names none, so a sheet that declares a layer of the renderer's chosen name merges into it and its rules rank beneath its own other layers; a fixed name, or a rule that a sheet must not use the renderer's, would close it (the first build, 12-18) | the next amendment, with item 3 |

---

## §8 Rows

What a check set for this draft must drive. The fixtures, bytes and runs are the implementations' (SITE §9).

| row | drives | a renderer passes when |
|---|---|---|
| **TH-1** | §2.1 rules 1–4 | nested fences by length, equal fences in order, a fence in a code block, an unclosed block at the end and a close fence that closes nothing each parse to the expected blocks |
| **TH-2** | §2.1 rule 5, §2.3 | a fence directly under a paragraph and between two list items ends them; the floor reading shows two lists and no fence text |
| **TH-3** | §2.1 rule 6 | `::: embed` is not a block |
| **TH-4** | §2.4 | a walk through `extends` finds the first styled name; a cycle and a ninth step end the walk |
| **TH-5** | §3.2 | a colour holding `url(x)`, a length with an unknown unit and an unknown name are each ignored, and the rest of the theme applies |
| **TH-6** | §3.2 contrast | a theme with `text` and `background` at 3:1 is reported non-conformant |
| **TH-7** | §3.3, §3.4 | a block's value is the block's override, over the scheme's, over `values` |
| **TH-8** | §4.1 | of a theme's two sheets, the first the renderer declares is applied; a renderer that declares none applies the values alone |
| **TH-9** | §4.2 | a `text/css` sheet whose `url()` names a resource outside the site loads nothing |
| **TH-10** | §4.3 | a block `pricing` extending `features` projects to `<div class="pricing features">`; values appear as custom properties on the root |
| **TH-11** | §5.3 | with the reader's choice set, the site's theme does not apply |
| **TH-12** | §6.2 | a site's bundle holds its theme and its sheets; a `theme` resolving outside the site is ignored |

---

## §9 Realization

| § | rule | rests on |
|---|---|---|
| §2 | fences are read from the page body | SITE §3.1, §4 (`app/site-page` `body`); no operation |
| §3 | the theme is a record in the tree | `system/tree` `get`; SITE §4's placement |
| §3.2, §4.2 | sheets, fonts and images are assets | SITE §4 `app/site-asset`; `EXTENSION-CONTENT` `get` for a pointer payload |
| §4.1 | one sheet is chosen | EMBED §5.3's selection over the renderer's declared `media_types` |
| §6.2 | the theme resolves within the site | `APP-CONVENTION-REFERENCE` §3.4 |
| §6.2 | the theme is in the site's closure, and taking a theme stores nothing new | SITE §6, §6.0; `EXTENSION-TREE` `snapshot`; core §1.4, §1.7 |

**No new operation.** A renderer reads a site exactly as it does today, and reads one more record.

---

## §10 What it costs each kind of renderer

- **A web renderer:** read fences before the markdown parser and wrap each block (§4.3); write the values as custom
  properties; apply a `text/css` sheet inside a confined page document, after G3; optionally let the values reach its
  own surfaces while the reader has chosen the site's look. A renderer whose theme binding names a registered palette
  publishes those palettes as `app/theme` records, which turns its palettes into the first theme set.
- **A desktop renderer with native controls:** drop fence lines (§2.3); read §3.2's colours and fonts onto its
  controls; optionally lay out blocks it knows, with §3.4's per-block values.
- **A static exporter:** the web renderer's projection, written to files with the theme (§5.2).
- **A game-engine front-end that already builds its theme from a tree entity:** build it from `app/theme`.
- **A terminal:** drop fence lines; at most, colours.

## §11 Amendment 1 — 2026-12-18: a family name has a form, the generic position takes the system fonts, a sheet sits over the user agent's defaults alone, and the values are a layer beneath every sheet `[MUST]` (§3.2, §4.3)

**From the first build** (TH-18h-1: eight styles as `app/theme` records, all conformant, the draft read as code).
It found sixteen things. Two are where a renderer cannot do the right thing, and two more sit in the same rules. Those
four are ruled here. The other twelve are open item 8, with the build's suggestions.

### 11.1 A family name has a form `[MUST]` (F8; amends §3.2's `font`)

§3.2 says a value's form is what makes it safe to hand to any renderer. A family name had none, and a web renderer
writes it into a stylesheet, so a name could close the declaration and carry a rule of its own.

- **A family name matches `[A-Za-z0-9 ._-]`, one to sixty-four characters**, and a renderer writes it quoted. A `font`
  value holding any other name is ignored, as every value that misses its form is.

### 11.2 The generic position takes the system fonts (F7; amends §3.2's `font`)

- **The last name of a `font` is one of `serif`, `sans-serif`, `monospace`, `system-ui`, `ui-serif`, `ui-sans-serif`,
  `ui-monospace`**, written unquoted. A renderer that has no system face for one uses the plain generic it names
  (`ui-serif` → `serif`; `system-ui` → `sans-serif`).

### 11.3 A sheet sits over the user agent's defaults alone; the values are a layer beneath it `[MUST]` (F13, F11; amends §4.3)

A sheet written for one web renderer must work in the next, so what lies beneath it is fixed too.

- **Beneath a `text/css` sheet are the user agent's default styles and nothing else.** A renderer's own styles (its
  frame, its controls) do not reach the page's document. That is §4.3 item 3 (*the page is its own document*) read for
  the cascade.
- **The renderer writes the theme's values, and each block's (§3.4), as rules in a cascade layer it declares before
  any sheet's**, never as a `style` attribute. A value written on an element would beat every rule a sheet layers, so
  a sheet could not restyle a block whose values the theme set.

### 11.4 Rows, and where the build's findings are

| row | requirement |
|---|---|
| `TH-13` | a `font` naming a family with `;`, `}` or a quote: the value is ignored and the renderer's own font is used. **Mutation:** the name written into the sheet |
| `TH-14` | a sheet rule over a block's custom property, where the theme also sets that block's value: the sheet's rule wins. **Mutation:** values written as a `style` attribute |

The build's own record of every finding is its renderer's fit note, beside its eight styles. Open items 2 and 8 carry
what it found.

**Rests on:** §3.2's form rule (a value that misses its form is ignored) · §4.3 item 3 · CSS cascade layers (`@layer`,
an ordered list declared before use) and the CSS `font-family` grammar. **No new record, field or value name.**

## §12 Amendment 2 — 2026-12-20: the frame is two things, and the sheet reaches neither `[MUST]` (§5.1, §5.3, §7 items 3 and 4)

**Origin.** The first web renderer built §5.1 and found its frame holds two different things that §5.1 names as one:
what it draws **for the site** (the site's navigation, its title, its breadcrumbs), and **its own controls** (its list
of sites, its switches). Reading *the frame* as both, it coloured its own controls from every site's palette.

### 12.1 §5.1 names the two parts

**§5.1's second sentence is replaced by:**

> A renderer draws two things around a site's pages. **What it draws for the site** (the site's navigation, its title)
> shows this site, and the site's values MAY colour it. **Its own controls** show the renderer, not the site, and a
> site's values reach them only as §5.3 allows: by the renderer's choice, while the reader has chosen the site's look.
> The sheet reaches neither (§4.2).

**Why not a MUST NOT on the renderer's controls**, as the build proposed. §5.3 already lets a renderer tint its own
surfaces with a site's values, so that a domain looks like one product from edge to edge; that is the reader's choice
and the renderer's, and it is the practice web browsers already ship for a page's theme colour. What the build hit is
that §5.1 did not say the renderer's controls are a second thing. A renderer that does not want a site's colours on
its controls does not choose §5.3's MAY. **Values only, never the sheet**: a value is a colour or a font in §3.2's
forms, so it can change how the renderer's controls look and never what they say or where they are.

### 12.2 Open item 4 is closed: a sheet stays in the page

A `text/css` sheet addresses §4.3's document and nothing else. What a renderer draws for the site is not that
document, so a sheet's selectors never run against it. Letting them would run an author's selectors outside the
document boundary §4.3 item 3 fixes. **A site that wants its navigation styled by its sheet puts the navigation in
the page.** No row is added: §4.2 and §4.3 already confine the sheet.

### 12.3 Open item 3: one renderer's evidence

The first web renderer maps 7 of §3.2's 8 colours and `font_body` onto what it draws for the site, and needs no new
core name. `on_accent` has no use there, and the type and spacing values stay the renderer's, since what it draws for
the site is control-sized. **That is one renderer of the three item 3 converges against**, so the item stays open.

**Rests on:** §4.2, §4.3, §5.3. **No new record, field or value name.**

## §13 Amendment 3 — 2026-12-20: a look the reader chose may be a whole theme, read as the site's would be (§5.3)

**Origin.** The first web renderer (AR-20c-2) offers the reader a choice §5.3 already admits, *"a particular look for
every site"*, in its fullest form: a theme record of the reader's choosing, drawn in place of every site's own, its
values and its sheet.

### 13.1 §5.3 gains a sentence

> A look the reader chose MAY be a theme record. It is read exactly as a site's own theme is (§3, §4.2–§4.4), against
> the same document, and its sheets are found where that theme is held. It changes no site: an export still carries the
> site's own theme (§5.2), and the site's own theme applies again when the reader's choice is withdrawn.

**Why a sentence and not a new rule.** §5.3 already lets the reader's choice outrank the site's. What it did not say is
that a reader's theme reaches no further than a site's would: the confinement is §4.2 and §4.3's, unchanged, so a
reader's sheet runs no selector outside the document a site's sheet addresses. The renderer built it so.

### 13.2 The text form of a theme (AR-20c-1): nothing to change here

This draft names no text form and no file. `theme.json` is not in it. A theme is an `app/theme` record, and the
corpus's one text form for a record is CBOR diagnostic notation (`ENTITY-CBOR-ENCODING` §8). What a site's source
directory calls the file an author edits is the publishing tool's choice, and is no protocol object. A tool that reads
a JSON form reads what the record cannot say (no integer and float distinction, no byte strings), and nothing in §3
asks for one.

**Rests on:** §3, §4.2–§4.4, §5.2, §5.3; `ENTITY-CBOR-ENCODING` §8. **No new record, field or value name.**
