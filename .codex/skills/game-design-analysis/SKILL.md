---
name: game-design-analysis
description: Analyze gameplay, mechanics, core loops, player decisions, difficulty, progression, content variety, and first-version design quality using established game design frameworks including MDA, flow/challenge-skill balance, self-determination theory, risk/reward, decision density, feedback loops, onboarding/mastery, and skill expression. Use when asked to review whether a mechanic is fun, deep, readable, balanced, meaningful, aligned with the game's core fantasy, or worth implementing before code changes.
---

# Game Design Analysis

Use this skill for design thinking, not implementation. Do not modify files unless the user explicitly asks.

## Core Workflow

1. Read `AGENTS.md`, `.ai-studio/studio.md`, and any relevant docs/design notes.
2. Inspect gameplay code/data only as evidence, not as something to change.
3. Identify the design object: mechanic, enemy, wave, buff, loop, UI feedback, progression system, or first-version milestone.
4. Select 3-5 lenses from `references/game-design-lenses.md`; do not apply every lens unless the user asks for a full audit.
5. Separate observed facts from design inference.
6. Produce actionable findings with severity and concrete design experiments.

## Default Lenses

For most gameplay reviews, use:
- MDA: mechanics -> dynamics -> aesthetics.
- Core loop: action, feedback, reward, escalation, return motivation.
- Decision quality: meaningful choice, tradeoff, information, consequence, timing.
- Flow: challenge/skill balance, boredom/frustration risk, mastery ramp.
- Risk/reward: danger, opportunity cost, payoff clarity, exploit risk.
- Feedback/readability: player can see, understand, predict, and learn.

For progression/economy, add:
- Sources/sinks, pacing, unlock cadence, compounding power, dead choices.
- Self-determination theory: autonomy, competence, relatedness/identity.

For content/enemies/waves, add:
- Content variety matrix: role, pressure type, counterplay, readability, combinability.
- Skill expression: novice success, expert optimization, mastery ceiling.

## Output Format

```markdown
## Design Summary
One paragraph with the current verdict.

## Frameworks Used
List the lenses selected and why.

## Findings
- P1: Blocks the intended player experience or first-version viability.
- P2: Weakens depth, readability, pacing, balance, or replayability.
- P3: Polish, clarity, or tuning opportunity.

Each finding:
- Evidence:
- Design impact:
- Recommendation:
- Smallest test:

## Design Experiments
3-5 small experiments that can validate the recommendations.

## Implementation Guardrails
What not to change yet, and which decisions need user approval.
```

## Project Bias

For this project, favor first-version clarity and player-readable depth over feature count. The game's identity appears to revolve around time-pressure traversal, time manipulation, grazing/collision rewards, enemy pressure patterns, and readable UI feedback. Protect those pillars unless the user says otherwise.

## References

Read `references/game-design-lenses.md` when a deeper audit is needed or when choosing lenses.

