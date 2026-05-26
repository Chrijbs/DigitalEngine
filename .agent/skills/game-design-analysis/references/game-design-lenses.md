# Game Design Lenses

This reference condenses established game design and motivation frameworks into practical audit questions for this project.

## Source Anchors

- MDA framework: Robin Hunicke, Marc LeBlanc, Robert Zubek, "MDA: A Formal Approach to Game Design and Game Research" (2004). Use it to connect mechanics, emergent dynamics, and intended player experience.
- Flow theory: Mihaly Csikszentmihalyi's challenge/skill balance. Use it to inspect boredom, anxiety/frustration, and mastery ramp.
- Self-Determination Theory: Deci and Ryan's autonomy, competence, and relatedness needs. Use it to inspect motivation, agency, mastery, and identity/attachment.
- Jesse Schell's lens approach: treat design questions as multiple focused lenses rather than a single universal checklist.

## 1. MDA Lens

Questions:
- Mechanics: What rules, inputs, timers, resources, enemies, rewards, and constraints exist?
- Dynamics: What behavior emerges when players interact with those mechanics under pressure?
- Aesthetics: What feeling should the player have: mastery, tension, speed, cleverness, risk, relief, power, discovery?
- Are mechanics producing the intended dynamics, or just noise?
- Is there a mismatch between what the system rewards and what the game claims to be about?

Good output:
- "This mechanic creates evasive routing under time pressure, supporting tension and mastery."
- "This reward encourages passive farming, fighting the traversal fantasy."

## 2. Core Loop Lens

Map:
1. Player action.
2. System response.
3. Feedback.
4. Reward or consequence.
5. New state or escalation.
6. Reason to continue.

Questions:
- Can the loop be explained in one sentence?
- Is the reward tied to the skill the game wants to teach?
- Does each loop iteration create a fresh decision or only repeat execution?
- Is the loop visible through UI/audio/VFX?
- Is there a short-term loop and a longer run/meta loop?

## 3. Decision Quality Lens

A decision is meaningful when the player has:
- Options.
- Information.
- Tradeoffs.
- Consequences.
- Time pressure or commitment cost.

Questions:
- Is the choice real, or is there one dominant answer?
- Does the player understand the risk before committing?
- Can expert players make better decisions than novices?
- Does the decision produce different outcomes, routes, timings, or rewards?
- Is the decision frequency appropriate, or does it become noise?

## 4. Flow And Mastery Lens

Questions:
- What does the player learn in the first 30 seconds, 3 minutes, and 10 minutes?
- Where can boredom appear because challenge is below skill?
- Where can frustration appear because challenge exceeds skill or feedback is unclear?
- Does the game give recovery windows after spikes?
- Are failures legible enough to support learning?
- Does mastery reduce friction while opening harder optimization, rather than making the game empty?

## 5. Risk/Reward Lens

Questions:
- What does the player risk: health, time, position, cooldown, combo, currency, opportunity?
- What is the reward: score, time, safety, power, progression, information, style?
- Is the payoff immediate, delayed, or compounding?
- Can players exploit the reward without taking the intended risk?
- Are high-risk actions visibly and emotionally rewarded?

## 6. Feedback And Readability Lens

Questions:
- Can players see the important state at the moment they need it?
- Are cause and effect clear: hit, graze, burst, fever, slow, fast, backlash, pickup, death wall?
- Does UI feedback compete with gameplay visibility?
- Are enemy tells, collision sizes, rewards, and cooldowns readable?
- Does audio/VFX reinforce state changes without hiding hazards?

## 7. Self-Determination Lens

Autonomy:
- Does the player choose routes, timing, loadout, risk level, upgrades, or play style?
- Are choices constrained in a way that feels tactical rather than forced?

Competence:
- Does the game teach skill, show improvement, and make failure understandable?
- Are rewards tied to player execution rather than opaque formulas?

Relatedness / identity:
- Does the game let the player form attachment to a build, style, device, module set, or mastery identity?
- For a solo arcade game, relatedness often maps to self-expression and identity rather than social connection.

## 8. Economy And Progression Lens

Questions:
- What are the sources and sinks?
- Are rewards paced to create anticipation rather than grind?
- Are there dominant upgrades, dead upgrades, or mandatory taxes?
- Does progression expand choices or only inflate numbers?
- Are short-run rewards and long-term upgrades aligned?
- Does meta progression undermine the skill challenge?

## 9. Content Variety Matrix

For each enemy/wave/buff/module, classify:
- Role: chaser, blocker, sniper, area denial, lure, timer pressure, reward bait, recovery, burst, utility.
- Pressure axis: spatial, timing, precision, speed, attention, resource, route planning.
- Counterplay: dodge, slow, burst, graze, bait, route, prioritize, ignore, collect.
- Readability: tell, silhouette, color, movement signature.
- Combination: what other content makes it interesting?

Look for:
- Same role repeated with only stat changes.
- Missing counterplay.
- Content that is individually fine but bad in combination.
- Variety that adds noise without new decisions.

## 10. Skill Expression Lens

Questions:
- What can a novice do reliably?
- What can an expert do better?
- Does mastery show in routing, timing, resource use, target priority, build planning, or execution?
- Are there advanced techniques that are discoverable and fair?
- Does the system reward style without making style mandatory?

## 11. First-Version Scope Lens

Questions:
- Is this required to prove the game's core fun?
- Does it strengthen the main loop or distract from it?
- Can it be implemented as a small testable slice?
- Can it be tuned with data/resources later?
- What can be cut without damaging the promise?

