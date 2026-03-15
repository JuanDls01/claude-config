---
name: ticket
description: Read an Asana ticket and explore the codebase. Start of the ticket-to-MR workflow.
user-invokable: true
---

# Phase 1: Explore Ticket

## Input
Asana ticket URL: $ARGUMENTS

## Steps

### Step 1: Setup artifact folder
- Extract the Asana task ID from the URL
- Create the folder: ~/.claude/workflows/<project-name>/tickets/<TICKET-ID>/. Examples: at-ccw, at-web-app-master (must be the same name as the repository)
- If the folder already exists, ask if the developer wants to overwrite or resume

### Step 2: Research the ticket
- Use a subagent (ticket-researcher) to:
  - Read the Asana ticket via API
  - Check parent task for linked resources
  - Write context.md to the artifact folder

#### context.md content guidelines
The goal of context.md is to be a **focused reference for implementation**. Apply this filter to every piece of information:

> "Does this help someone implement the solution? If not, leave it out."

**Always include:**
- Ticket title and Asana URL
- Full description and acceptance criteria (verbatim — this is the source of truth)
- Key requirements extracted from the description
- Parent task context ONLY if it adds actionable info (e.g., linked specs, design docs, broader scope that affects implementation)
- Open questions or ambiguities that could block implementation

**Omit unless directly relevant to implementation:**
- Project management metadata (status, sprint, priority, points, assignee, team, dates)
- Empty sections (no subtasks, no comments, no links — don't write "None found")
- Comment history that is just status changes or assignments
- Subtasks/parent tasks that don't add context beyond what the description already says

The principle: a developer reading context.md should immediately understand WHAT to build, the CONSTRAINTS, and WHAT'S UNCLEAR — nothing else.

### Step 3: Handle Figma (if found)
- If context.md contains a Figma URL, tell the developer:
  "This ticket has a Figma design linked: [URL]. Please paste a screenshot
   of the relevant design so I can understand the visual requirements."
- Wait for the developer to paste the screenshot
- Add any visual observations to context.md

### Step 4: Explore the codebase
- Use a subagent (codebase-explorer) to:
  - Read context.md
  - Search for related files, components, hooks, services
  - Write exploration.md to the artifact folder

### Step 5: Present summary
- Read context.md and exploration.md
- Present a clean summary to the developer:
  - What the ticket asks for
  - What files are involved
  - What patterns to follow
  - Any concerns or questions
- Ask: "Ready to plan? Run /plan-ticket to create the implementation plan."

## Important
- NEVER start coding in this phase
- NEVER modify any source files
- If the Asana API fails, ask the developer to paste the ticket description manually
- Keep the main session context clean — subagents do the heavy reading