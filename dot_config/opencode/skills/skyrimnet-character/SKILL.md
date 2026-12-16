---
name: skyrimnet-character
description: Use when creating, drafting, revising, or refining a SkyrimNet character profile — the per-save player bio pasted into the SkyrimNet dashboard under Characters → Player. Triggers on requests to build a character profile, write or improve character bio fields, or invent character concepts for a SkyrimNet playthrough — or to insert, update, and save the profile directly into the running Magelight UI (dashboard) instead of handing back paste text.
---

# SkyrimNet character profiles

Build the ten paste-ready bio fields for a SkyrimNet **player character** (dashboard → Characters → Player, per-save). Out of scope: NPC/actor profiles, non-SkyrimNet characters.

## Flow

1. **Core idea.** Provided → restate it in a sentence or two and move on. Missing → pitch **2–3 fully-formed concepts** (race and culture, start and situation, hook or secret, tone); the user picks or remixes before any drafting.
2. **Refine.** Ask only about load-bearing missing pieces, one question at a time: theme/tone, the quirk or hook, starting kit and mechanical deal-breakers, public face vs. secrets. Stop once the story can carry all ten fields. A rich brief needs no questions.
3. **Draft all ten fields** in dashboard order, per the contract below.
4. **Deliver in chat.** Heading = dashboard field name; paste text under it; nothing inside a field but the field text. State the paste target. Write a repo doc only when asked: `docs/playthrough/YYYY-MM-DD-<name>-<tagline>.md` — status line, the ten fields, integration notes (diary voice, memory hooks, TTS pronunciation alias); mirror the format of `docs/playthrough/2026-12-16-celedris-warlocks-thrall.md`. If the user asks you to insert or save the fields into the dashboard yourself, run **Direct insert into the dashboard** below (deliver the chat text too unless told otherwise).
5. **Revise** only the fields that changed.

## Field contract

| # | Field | Seen by others | Write it as |
|---|---|---|---|
| 1 | Summary | yes | 3–6 sentences: role, surface behavior, primary traits, one or two observable anchors (an object, a scent). Brief — it rides along in prompts. |
| 2 | Interjects | no | Topics/themes that pull the character into a conversation, and where they hold back or leave. Not dialogue samples. |
| 3 | Background | no | Narrative, essential and role-relevant only. Ends at the playthrough's threshold: state the pull, never narrate the pivotal decision — that belongs to the player, not the profile. |
| 4 | Personality | no | Surface / middle / core layers, then quirks. Values, biases, what makes them violent, what softens them. |
| 5 | Appearance | yes | Brief and distinguishing; observable traits and presentation only. |
| 6 | Aspirations | no | Short list of long-term goals. DynamicBio auto-fills this block from diary events, so one line is enough — or leave it to play. |
| 7 | Relationships | no | Bullets: `Name: who they are, the shape of the bond, what it costs.` |
| 8 | Occupation | no | Job functions, the daily loop, typical activities. |
| 9 | Skills | no | Bullets of capabilities useful in interactive scenarios; include signature gear when it defines them. |
| 10 | Speech Style | no | The mechanics of the voice: tone, grammar, mannerisms, tells, what flattens or warms it. Never example quotes. |

## Direct insert into the dashboard (on request)

When the user asks you to insert, update, or save the fields into the running Magelight UI yourself (dashboard at `http://localhost:8090` while the game runs; its API is `?api=` RPC on the same origin), run these steps in order — each is required:

1. **Read state.** `GET /characters?api=list` (Player = the entry with `isPlayer: true`; a `currentSaveId` present = a playthrough is loaded). Then `GET /characters?api=get&path=characters/player_special.prompt` and **save the returned `content` to a scratch file** — that is your restore path.
2. **Survey layers.** `GET /characters?api=list-save-specific-bios&characterName=player_special.prompt`. Bios listed for other saves are authored content belonging to those saves — leave them alone. The base layer (`skyrimnet.base`) stays the blank template.
3. **Build content.** One `{% block field %}text{% endblock %}` per field, canonical order: summary, interject_summary, background, personality, appearance, aspirations, relationships, occupation, skills, speech_style. Plain text inside blocks; when editing an existing bio, keep its scaffolding and change only the intended blocks.
4. **Validate.** `POST /characters?api=validate` with `{"content": ...}` — require `isValid: true` and `errors: []`. Never save unvalidated content.
5. **Save.** `PUT /characters?api=update` with `{"path": "characters/player_special.prompt", "content": ...}` — the same call the UI Save button makes; the plugin routes it to the winning layer (save-specific for the loaded save). The response repeats server-side validation.
6. **Reload.** `POST /prompts?api=reload` — pushes the change into the running game (`success: true`, template count).
7. **Verify.** Re-GET and diff block-for-block: exactly the intended deltas, nothing else. Report the winning layer from the PUT's provenance.

Caveats: `bioInfo` in GET responses lags and omits blocks — diff the `content`; that is what prompts render. An OmniSight appearance capture renders over the `appearance` block when one exists (recapture in-game to refresh it). An open dashboard page needs an F5 to show the change.

## Hard rules

- **Stranger Test.** Summary and Appearance are seen by others: observable facts and public reputation only. Secrets, crimes, and true history stay out; the cover story is what appears.
- **Plain text.** No markdown inside fields (no `**`, `#`, links). Simple `- ` bullets in Relationships and Skills only.
- **Token discipline.** Summary and Appearance stay brief; Background may run long but carries nothing irrelevant to the current role.

## Craft notes

- Anchor with concrete handles — an object never removed, a scent, a habit — and let them recur across fields so the model can pick them up.
- The profile is a state, not a story arc: keep the ending open.
- Mechanics are described, not built: state the rule once in prose ("nothing holds in her; she cannot cast"), no perk talk.
- Ground in real Skyrim places, factions, and starts; Alternate Start / Live Another Life starts work well.
- Hard-to-pronounce name → suggest a TTS pronunciation alias for the dashboard.
