---
name: ux-writing
description: Style guide for user-visible UI copy: labels, buttons, headings, placeholders, toasts, validation, errors, empty states and confirmations. Use when writing, editing or reviewing microcopy in UI code, translations, mockups or prototypes.
tags: [design, ux, copy]
---

# UX writing style guide

Applies to every text string users see in an interface: labels, buttons, headings, placeholders, hints, toasts, validation errors, empty states, confirmation modals, translations, mockups and prototypes. Do not use for code comments, logs, commit messages or technical docs (use `skill:docs-style` or `skill:ste`). Never use lorem ipsum or "Click here".

## 1. Core principles
- **Clear:** one idea per sentence; lead with the action or key fact.
- **Simple:** everyday words; avoid bureaucratic phrases ("in order to", "be advised", "resulting in").
- **Active voice:** "This change deletes the draft", not "The draft will be lost".
- **Polite and direct:** semi-formal, calm, no slang, no jokes and no exclamation marks.
- **Consistent spelling:** follow the project's locale in `.crew/context.md` (default UK English in crew: behaviour, authorise, licence, organisation).

## 2. Capitalisation by element
| UI element | Style | Example |
|---|---|---|
| Page headings, subheadings, modal titles | Title Case | Bank Details |
| Form field labels, table headers, card headers | Title Case | Date of Birth |
| Buttons and links | Sentence case | Create workspace |
| Status badges, options, enum labels | Sentence case | Pending approval |
| Hints, descriptions, full messages | Sentence case | Enter the full billing address. |
| Input placeholders | Sentence case + `...` | Search by name... |

In Title Case, keep short prepositions/articles/conjunctions lower case (`a`, `an`, `the`, `of`, `and`, `or`, `to`, `in`, `on`, `for`, `by`, `with`, `at`, `from`) unless first or last word. Keep acronyms (`ID`, `URL`, `API`, `VAT`) in their standard case.

## 3. Punctuation
- Full sentences end with a full stop; labels, headings, buttons and short fragments have no full stop.
- Never splice two sentences with a comma — use a full stop ("Unable to load. Please try again later.").
- Keep a comma after introductory clauses ("If the ID is missing, contact support.").
- Avoid exclamation marks in warnings and errors.
- Use contractions for positives (`you're`, `it's`) when natural, and write negatives in full (`cannot`, `do not`, `will not`, `is not`) so critical negatives are never misread.

## 4. Standard wording patterns
| Message type | Pattern | Example |
|---|---|---|
| **Success toast** | `<Thing> <past-tense verb>` (no stop) or full sentence | `Role created` / `Settings saved successfully.` |
| **Error message** | `Unable to <action>.` + what to do next (never "Something went wrong" or "Oops") | `Unable to save changes. Please try again later.` |
| **Technical fault** | Name it `technical error` consistently | `Unable to load orders due to a technical error. Please try again later.` |
| **Validation** | State the rule, not blame | `Enter a valid email address.` |
| **Empty search** | `No <things> found` (no stop) | `No matching orders found` |
| **Empty list** | Calm notice + helpful next step (`skill:ui-canvas-design`) | `There are no projects yet. Create a project to get started.` |
| **Confirmation** | State the irreversible effect, then ask `Would you like to proceed?` (or match the button verb) | `This record will be permanently deleted. Would you like to proceed?` |
| **Instructions** | Start with `Enter` (typing) or `Select` (choices), not "indicate" or "specify" | `Select a billing country.` |

Watch common pairs: `email` (not `e-mail`), `log in` (verb) vs `login` (noun), `look up` (verb) vs `lookup` (noun).

## 5. Exceptions and code hygiene
- **ARIA labels and alt text:** keep clear screen-reader wording; do not strip accessibility context for brevity.
- **Placeholders for formats** (`dd/mm/yyyy`, `mm/yyyy`) stay lower case without ellipsis.
- **Interpolation and i18n keys:** never alter template variables (`{{ name }}`), HTML tags or existing translation key names when editing copy; reuse existing keys before adding new ones.
- **Scope:** restyle only the text touched by the current task; note unrelated copy issues separately.

## 6. Quick review checklist
- [ ] Correct case per UI element (Title Case vs sentence case).
- [ ] Full stops on full sentences only; no comma splices; no exclamation marks.
- [ ] Active voice, full-word negatives (`do not`, `cannot`), consistent terminology.
- [ ] Errors start with `Unable to...` and tell the user what to do next; confirmations state the effect before asking.
- [ ] No lorem ipsum, no real personal data and no broken i18n keys or placeholders.
