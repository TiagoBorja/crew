---
name: docs-style
description: Technical documentation style combining Google developer documentation style with ASD-STE100 rules for voice, sentence length, procedures and API text. Use when writing or reviewing READMEs, guides, runbooks, ADRs, changelogs or API docs.
tags: [docs, style]
---

# Technical documentation style

Based on the [Google developer documentation style guide](https://developers.google.com/style) (CC BY 4.0) combined with ASD-STE100 rules (see `skill:ste`). Use for READMEs, guides, runbooks, ADRs, changelogs and API descriptions; do not use for casual chat replies (use `skill:skip-the-essay`).

## 1. Voice and tone (Google)
- Address the reader as "you". Do not use "we" for the code's authors.
- Use present tense: "The service returns 404", not "The service will return 404".
- Use active voice: "The worker sends the event", not "The event is sent".
- Stay direct and neutral. Cut filler and marketing words ("simply", "just", "easy", "powerful").
- Match the project's spelling variant in `.crew/context.md` (default UK English in crew: behaviour, authorise, licence). Keep code, identifiers and quoted UI text verbatim.
- Use inclusive terms: "allowlist" and "denylist", "primary" and "replica".

## 2. Sentences and vocabulary (ASD-STE100)
- **Sentence length:** <= 20 words in a procedure step; <= 25 words in a description.
- **Paragraphs:** one topic each, <= 6 sentences.
- **Consistent terms:** use one term for one concept across the repo; do not alternate synonyms.
- **Noun clusters:** at most three nouns in a row.
- **No phrasal verbs** when a single verb exists ("configure" instead of "set up", "start" instead of "fire up", "find" instead of "look up").
- **No contractions:** write "do not", "it is".
- **Abbreviations:** spell out at first use, then use the short form.
- See `skill:ste` for the full word list and sentence rewrites.

## 3. Procedures
- Numbered list, one action per step, starting with an imperative verb.
- Put the condition or location **before** the action: "If the build fails, run `make clean`."
- Put a warning or caution **before** the step it applies to, never after.
- Put the expected result in a separate sentence after the action when helpful.
- Prefix optional steps with `Optional:`.
- Keep commands copy-paste ready with placeholders in `<ANGLE_BRACKETS>` explained right below.

## 4. Formatting (Google)
- **Headings:** sentence case; task headings start with a bare verb ("Configure the cache"), concept headings with a noun ("Cache architecture"). Never skip heading levels.
- **Code font:** commands, paths, filenames, symbols, HTTP methods, status codes, env vars and config keys.
- **Bold:** UI controls the reader interacts with; avoid bold or italics for general emphasis.
- **Lists:** numbered for sequence, bulleted otherwise. Introduce with a complete sentence ending in a colon. Keep grammatical structure parallel.
- **Links:** descriptive text ("see the [migration runbook](...)"); never "click here".
- **Tables:** for multi-attribute comparisons; never put procedures in tables.
- **Dates:** `YYYY-MM-DD`.

## 5. API descriptions
- First sentence: present tense, third person without subject ("Returns the order for the given ID.").
- Summary line: sentence-case verb phrase, no trailing full stop ("Create an order").
- Describe what and why, not implementation details; state units, formats, ranges and `null` behaviour.

## 6. Review checklist
- [ ] Every procedure step has one action and <= 20 words; descriptions <= 25 words.
- [ ] No contractions, no phrasal verbs, no noun cluster over three nouns.
- [ ] Sentence-case headings, code font for technical tokens, descriptive link text.
- [ ] Consistent terminology and project spelling outside code and quoted strings.
