# Brief Anatomy

A skill-creation brief that reliably yields a directive, effective skill has eight
parts. Fill each with topic-specific content; turn unknowns into instructions for
the downstream agent, never blanks. Write the brief in the user's language.

The output is meant to be handed to the skill-creator, so it may begin with the
invocation line `/anthropic-skills:skill-creator` followed by the brief body.

## The eight parts

### 1. Objective — the capability, concretely
State what the skill should let an agent *do*, and in *what situations* it should
act. Name the concrete outcome, not the topic in the abstract.
- Weak: "a skill about accessibility."
- Strong: "a skill that audits a web UI against WCAG 2.1 AA and returns
  prioritized, file-located fixes — triggered whenever someone asks to check
  contrast, keyboard nav, or screen-reader behavior."

### 2. Research mandate
Instruct the agent to gather real material before writing: search the web,
inspect public repositories, and find existing skills / agent-rules / prompt
collections on the topic. The skill must be grounded in established practice and
the best existing artifacts, not invented from memory. Ask it to note what the
good existing ones do well and where they fall short (the gap to beat).

### 3. Reference materials to inspect
List any repos, docs, products, or skills the requester admires, with a concrete
instruction to examine them and a statement of *what to adopt* (folder structure,
naming conventions, a workflow, a tone). If none are supplied, instruct the agent
to find and propose 1–3 authoritative references and confirm them before relying
on them.

### 4. Synthesis + essential-vs-secondary triage
Ask the agent to present a summary of findings and then **triage**: what is
*essential* to bake into the skill (applied on nearly every use) versus what is
*secondary* and belongs in on-demand reference files. This protects focus and maps
directly to progressive disclosure (lean SKILL.md, depth in references). Require
that the requester gets to decide the final shape from this summary.

### 5. Scope / decomposition decision
Force an explicit call: does one skill suffice, or should this be **split into
several**? The useful axis is usually *mode/stage of work* — e.g. design vs.
implementation vs. review, or scaffolding vs. maintenance — because skills trigger
on what the agent is *doing*. Tell the agent to flag this rather than ship a
single bloated, generic skill that does everything weakly.

### 6. Effectiveness bar
Demand a skill that is opinionated and operational: it decides which approach to
use, directs concrete steps/output, and (where the domain allows) produces
verifiable results. Explicitly reject the wishy-washy "consider doing X" style.
Pair rules with concrete patterns/templates where the topic is code- or
artifact-shaped.

### 7. Constraints & preferences
Capture the known boundaries: stack/language, target audience and their jargon
level, runtime/environment, required output format, length limits, and any hard
musts / never-dos. State only what's known; leave the rest to the agent's research
and the skill-creator's own interview.

### 8. Process expectations
Set how you want the work run: interview to capture intent, keep the requester in
the loop, present decisions before finalizing, and (when outputs are objectively
checkable) set up test cases / evals. Note that the skill-creator already does
much of this — the brief just signals the bar.

## How to fill unknowns (don't leave blanks)

Every gap becomes a directive, not an empty slot:
- Unknown best library/tool → "research the leading options for X and recommend
  one with rationale."
- Unknown folder layout → "propose a structure based on the reference repo and
  confirm with me before scaffolding."
- Unknown scope → "assess whether this needs one skill or several and advise
  before drafting."

## Quality bar (apply before handing off)

A strong brief is **specific** (names the concrete capability and triggers),
**grounded** (mandates real research and names references), **focused** (asks for
essential-vs-secondary triage), **decisive** (forces the scope call), **directive**
(demands action over description), and **collaborative** (keeps the requester
deciding the final shape). If any of these is missing, the resulting skill drifts
toward generic — strengthen the brief before launching the skill-creator.
