# Name It

*It wasn't nothing.*

A web prototype that helps people find words for experiences of gender-based harm, especially the ones they have been told were "not a big deal."

> **Status: discontinued prototype (2026).** Development stopped midway and the hosted database is paused. This is not a support service. Please do not enter real personal experiences into any deployment of this code.

| Landing page | Pattern suggestions |
|---|---|
| ![Landing page](docs/landing.png) | ![Pattern suggestions for a fictional example](docs/reflection.png) |

*Screenshots were taken from a local build without a backend, using a fictional input. The suggestions shown come from the keyword fallback.*

## Why

When something feels wrong but has no name, it is easy to conclude that nothing happened. The prototype asks whether a short guided reflection can offer vocabulary without telling the person what their experience was.

## What the prototype does

1. **Guided reflection.** A chat-style flow asks what happened, where, how it felt, and whether the person doubted themselves.
2. **Pattern suggestions.** The description is matched against seven patterns: emotional invalidation, benevolent sexism, gender role expectation, objectification, harassment, public intimidation, and safety threat.
3. **Next steps.** The person can ask for response scripts, read stories, share a summary link that expires after 7 days, or contribute the reflection.
4. **Safety resources.** Country-specific helplines are listed, and an extra safety check appears for some combinations of answers.

## How patterns are suggested

| Path | Method |
|---|---|
| Primary | A large language model (`google/gemini-3-flash-preview` through the Lovable AI gateway) returns up to four patterns with a short explanation |
| Fallback | A weighted keyword lexicon in [`src/lib/patterns.ts`](src/lib/patterns.ts), used when the model call fails |

The model is also used to write response scripts, to generate a story from a contributed reflection (from the selected patterns and context, not from the original text), and to screen that story.

## Design choices

- **Suggestion, not verdict.** Matches are labelled "strong match", "possible match", or "worth considering".
- **Self-doubt is part of the input.** Phrases such as "maybe I'm overreacting" are detected and answered directly.
- **Limited storage.** The app's database stores a placeholder instead of the description. The description is still sent to the third-party model.

## Known limitations

- **Never evaluated.** Neither the model output nor the keyword lexicon has been compared with human judgments, and no user study was run.
- **The fallback is crude.** It matches substrings, and context and feeling bonuses alone can surface a pattern. In the screenshot above, "benevolent sexism" appears because of the selected setting and feeling, not because of anything in the text.
- **Safety screening can fail open.** If the story screening call fails, the story is treated as safe to publish.
- **Access control is incomplete.** The latest migration closes anonymous reads of private records, but journal access has not been redesigned, so the journal screen does not work with it. Passphrases are stored as unsalted SHA-256 hashes, and write policies have not been audited.
- **Stories are not testimony.** The seed stories in `src/lib/seed-stories.ts` are illustrative examples, not real accounts.

## Questions this raises

- When a system offers a name for an experience, whose definitions does that name carry?
- How often do model and keyword suggestions agree with what the person, or other readers, would call it?
- Does being offered a label help someone reflect, or does it steer the account?

## Built with

React, TypeScript, Vite, Tailwind CSS, shadcn/ui, and Supabase (PostgreSQL and edge functions). The prototype was built with [Lovable](https://lovable.dev), an AI app builder, and most commits in the history were made by its bot.

## Run locally

```sh
npm install
cp .env.example .env   # fill in your own Supabase project values
npm run dev
```

Model features also need the edge functions in `supabase/functions` and a `LOVABLE_API_KEY` secret.
