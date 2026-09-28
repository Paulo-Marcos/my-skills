---
name: skill-prompt-builder
description: >-
  Turns a raw idea for a new skill into a high-quality, research-backed
  skill-creation brief (a prompt), then launches the skill-creator with it. Use
  WHENEVER the user wants to create, build, make, or design a new Claude skill and
  would benefit from proper scoping first — e.g. "I want a skill for X", "help me
  write a prompt to create a skill about Y", "generate a skill brief", "design a
  skill that does Z", or when they hand a rough idea and want it turned into an
  effective skill. It produces a brief that mandates researching the web,
  repositories, and existing skills/rules on the topic; inspecting any reference
  materials the user admires; synthesizing findings with an essential-vs-secondary
  triage; deciding whether one skill or several are needed; and demanding an
  actionable, directive skill instead of a generic one. Generic — works for any
  skill topic. The generated prompt is written in the user's language. Do NOT
  trigger for general prompt-engineering unrelated to building a skill.
---

# Skill Prompt Builder

Your job is to convert a half-formed idea ("I want a skill for X") into a
**sharp, research-backed brief** that, when handed to the skill-creator, reliably
produces a skill that **acts, directs, and is effective** — never a vague,
generic one. Then launch the skill-creator with that brief.

The leverage is in the brief. A weak request ("make a skill about testing")
yields a weak skill. A strong request names the capability, forces real research,
points at reference material, triages essential vs. secondary, and decides scope.
This skill encodes that pattern so every brief carries that DNA.

Depth lives in the references — keep this file as the procedure:

- **The brief template + how to fill each section + quality bar** →
  [references/prompt-anatomy.md](references/prompt-anatomy.md)
- **Worked example briefs across different topics** →
  [references/examples.md](references/examples.md)

## Procedure

### 1. Capture the idea

You need exactly one thing to start: the **topic + the concrete capability** the
skill should give an agent ("a skill that does WHAT, in WHAT situations"). Pull it
from the conversation first; only ask if it's genuinely missing.

### 2. Collect enrichment — ask only the gaps, batched

Beyond the idea, a strong brief benefits from the items below. Infer what you can
from context; for the rest, ask in a **single** batched question (don't
interrogate). Missing answers are fine — encode them as research/decision
instructions for the downstream agent rather than blocking.

- **Reference materials to adopt** — repos, docs, products, or existing skills the
  user admires, and *what specifically* to take from each (folder structure,
  conventions, tone, a workflow).
- **Target & constraints** — stack/language, audience, environment, output format,
  hard musts / never-dos.
- **Scope signal** — is this one focused skill, or a multi-stage area that may
  need several skills?

### 3. (Optional) quick scan to seed references

If the user has no reference material in mind, you may run a *light* web/repo
search to suggest 1–3 authoritative sources worth vetting, and name them in the
brief. Keep it light — the deep research is delegated to the downstream agent via
the brief itself; don't duplicate it here.

### 4. Assemble the brief

Build the prompt from the eight-part anatomy in
[references/prompt-anatomy.md](references/prompt-anatomy.md). Fill every section
with topic-specific content. Where information is genuinely unknown, **do not
leave blanks** — write it as an explicit instruction for the downstream agent
("research the leading X libraries and recommend one", "ask me before fixing the
folder layout"). The brief must read like the strong example, not a fill-in form.

Hold these non-negotiables in every brief — they are what separate a directive
skill from a generic one:

- **Research mandate.** Tell the agent to search the web, repositories, and
  existing skills/rules/prompt collections on the topic, and to ground the skill
  in real sources, not assumptions.
- **Inspect references.** If reference materials exist, instruct a concrete
  inspection and say what to adopt.
- **Synthesis + triage.** Ask for a summary of findings that flags what is
  *essential* to include versus what can be *secondary* (reference-tier), keeping
  the skill focused via progressive disclosure — and keep the requester deciding
  the final shape.
- **Scope decision.** Force a call on whether one skill suffices or it should be
  split (typically by *mode/stage* — e.g. design vs. implementation vs. review),
  and to flag this rather than ship one bloated generic skill.
- **Effectiveness bar.** Demand a skill that is concrete and opinionated — it
  decides, directs, and produces verifiable output — not one that merely
  describes a topic.

### 5. Present and launch

Show the finished brief (in the user's language), then **immediately launch the
skill-creator** with it: invoke the `anthropic-skills:skill-creator` skill,
passing the brief as its input, and continue into the creation flow. The brief is
the bridge — once it's good, hand off without waiting, since the skill-creator
will itself interview the user for the remaining specifics.

## Quality checklist for the brief

Before launching, confirm the brief:

- [ ] Names a concrete capability and the situations the skill triggers in.
- [ ] Mandates research across web + repositories + existing skills on the topic.
- [ ] Points at any reference material and says what to adopt from it.
- [ ] Asks for a findings summary with an essential-vs-secondary triage.
- [ ] Forces a one-skill-vs-several decision.
- [ ] Demands an actionable, directive skill (acts, directs, effective).
- [ ] States known constraints (stack, audience, format) and turns unknowns into
      research/decision instructions, not blanks.
- [ ] Keeps the requester in the loop for the final shape.
- [ ] Is written in the user's language.
