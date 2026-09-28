# Worked Example Briefs

Three briefs across different topics, showing the eight-part anatomy applied
generically. Match the depth and directiveness of these; adapt to the topic and
write in the user's language. The first is the flagship — it's the kind of request
that produced a focused, directive skill rather than a generic one.

---

## Example 1 — flagship: a Domain-Driven Design skill

> /anthropic-skills:skill-creator
>
> I want to create a skill for Domain-Driven Design.
>
> **Research first.** Search the web and public repositories for the main
> existing skills, agent-rules, and prompt collections about DDD. Find what's out
> there, what the good ones do well, and where they fall short — I want this skill
> to beat them, not repeat them.
>
> **Then summarize and triage.** Give me a summary of the most important and
> relevant findings, and tell me what you think is *essential* to bake into the
> skill versus what can stay *secondary* (reference material). I'll decide the
> final shape from your summary.
>
> **Inspect this reference:** https://github.com/amantinband/clean-architecture —
> I like a lot about it, especially how it structures the project folders, which is
> something I want to adopt. Examine it and extract the structure and conventions.
>
> **Scope it honestly.** If you think more than one skill is needed for different
> stages, tell me — a generic catch-all skill is useless. I want a skill that can
> *act, direct, and be effective*: it decides which building block to use, where
> each file goes, and the concrete shape of the code.

*Why it works:* concrete capability, explicit research mandate, a named reference
with what to adopt, an essential-vs-secondary triage, a forced one-vs-many scope
decision, and a hard effectiveness bar — with the requester keeping the final say.

---

## Example 2 — a tooling skill: PDF form filling

> /anthropic-skills:skill-creator
>
> I want a skill that fills out PDF forms programmatically — given a PDF with form
> fields and a set of values, it should populate the fields and save a new PDF,
> and handle flattening so the result isn't editable when asked.
>
> **Research first.** Look at how existing PDF skills and libraries handle form
> fields (AcroForm vs. XFA), and which Python libraries are most reliable for this
> — compare the leading options and recommend one with rationale.
>
> **Summarize and triage** the findings: what's essential (field detection,
> value mapping, flattening) versus secondary (edge cases like XFA, digital
> signatures) that can live in reference files.
>
> **Effectiveness bar:** it should be code-shaped — bundle a reusable script
> rather than re-deriving the approach each time, and handle the common failure
> modes (missing fields, type mismatches) explicitly.
>
> **Scope:** I expect one skill here, but tell me if reading/extracting from PDFs
> deserves to be separate from writing/filling them.
>
> **Constraints:** Python, runs in a CLI environment; output is always a new file,
> never overwriting the source. Set up test cases with a sample form PDF.

*Why it works:* names a concrete deliverable, turns the "which library" unknown
into a research-and-recommend instruction, triages scope, demands a bundled script
(directive), and asks for verifiable test cases.

---

## Example 3 — a writing/style skill: release notes

> /anthropic-skills:skill-creator
>
> I want a skill that writes release notes from a set of merged pull requests or a
> changelog diff — grouped by type (features, fixes, breaking changes), in a
> consistent voice, ready to publish.
>
> **Research first.** Look at how well-regarded projects format their release
> notes and any existing skills/templates for changelogs; identify the conventions
> worth standardizing on (Keep a Changelog, Conventional Commits grouping).
>
> **Inspect references:** the changelogs of a couple of projects I admire — adopt
> their grouping and tone. Find good candidates and confirm with me.
>
> **Summarize and triage:** essential = parsing PR titles/labels into groups and
> the output template; secondary = niche cases like monorepo per-package notes.
>
> **Scope:** likely one skill; flag it if generating notes vs. *summarizing a
> single PR* should be split.
>
> **Effectiveness bar:** give me a fixed output template the skill always follows,
> and concrete rules for turning a commit/PR line into a user-facing bullet — not
> vague style advice. This is a subjective-output skill, so favor a worked example
> over rigid assertions, and don't force quantitative evals.

*Why it works:* even for a subjective, prose-output skill it stays directive (a
fixed template, concrete transformation rules), mandates research and references,
triages scope, and correctly signals that heavy evals don't fit this skill type.
