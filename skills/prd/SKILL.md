---
name: prd
description: Generate a structured PRD from a ticket URL for autonomous implementation loops. Supports Asana and Linear.
user-invokable: true
---

# Skill: /prd

## Input
Ticket URL or ID: $ARGUMENTS

## Steps

### Step 1: Detect provider and setup
- Parse the input to determine provider:
  - URL contains `asana.com` → provider = **asana**, extract the numeric task ID from the URL
  - URL contains `linear.app` → provider = **linear**, extract the issue identifier from the URL
  - Not recognized → ask the developer to paste the ticket description manually and skip Step 2
- Create the folder: `~/.claude/ralphs/<TICKET-ID>/`
- If the folder already exists and contains a `prd.md`, ask the developer if they want to overwrite or keep the existing PRD

### Step 2: Research the ticket
- Check that the required env var exists:
  - Asana → `$ASANA_PAT` must be set
  - Linear → `$LINEAR_API_KEY` must be set
  - If not set, tell the developer which env var to configure and stop
- Launch the appropriate subagent: `ticket-researcher-{provider}`
  - Pass the ticket ID and output path: `~/.claude/ralphs/<TICKET-ID>/raw-ticket.md`
- The subagent will produce a standardized `raw-ticket.md` file

### Step 3: Explore the codebase
- Launch the `codebase-explorer` subagent with:
  - The path to `raw-ticket.md`
  - The current working directory as the project root
- Output: `~/.claude/ralphs/<TICKET-ID>/exploration.md`

### Step 4: Generate the PRD
- Read `raw-ticket.md` and `exploration.md`
- Combine ticket data + codebase exploration into a structured PRD
- Write to `~/.claude/ralphs/<TICKET-ID>/prd.md`

#### PRD format

```markdown
# PRD: <Ticket Title>

## Metadata
- **Ticket**: <ticket URL>
- **Type**: <BUG | FEATURE | TASK | REFACTOR>
- **Priority**: <HIGH | MEDIUM | LOW>
- **Due date**: <if set, otherwise omit line>
- **Parent**: <name + brief context, only if exists>
- **Created**: <YYYY-MM-DD HH:MM timestamp>

## Overview
<1-2 paragraph summary of what needs to be done and why>

## Solution Approach
<Recommended approach for implementation>
<Alternatives considered and why they were discarded>

## Acceptance Criteria

\```json
[
  {
    "id": "AC-1",
    "category": "functional|ui|technical|testing",
    "description": "Clear description of what must be true",
    "steps": [
      "In `path/to/file.ts`, confirm that function X now accepts parameter Y",
      "Run `npm test -- --grep 'test name'` and verify it passes"
    ],
    "priority": "high|medium|low",
    "passes": false
  }
]
\```

## Technical Context
<Key files, patterns, and architecture notes from codebase exploration>
<Include specific file paths that will likely need changes>

## Implementation Notes
<Patterns to follow, reference code with file paths>
<Any gotchas or non-obvious constraints>

## Constraints
<Any technical or business constraints extracted from ticket>
```

#### Type-specific PRD guidance

- **BUG**: Include "Current Behavior" and "Expected Behavior" subsections in Overview. Include root cause analysis in Solution Approach.
- **FEATURE**: Include scope boundaries in Overview (what's in scope vs explicitly out of scope).
- **REFACTOR / TECHNICAL**: Include before/after comparison in Solution Approach.

#### Acceptance Criteria extraction rules
1. **Explicit ACs** from the ticket description → include verbatim, category "functional"
2. **Subtasks** → each becomes an AC item (use subtask name as description)
3. **Implicit requirements** → extract from description (e.g., "must work on mobile" → responsive AC)
4. Each AC must have concrete, actionable verification steps:
   - Reference specific file paths: `in \`path/to/file.ts\`, confirm that...`
   - Reference specific commands: `run \`npm test\` and verify...`
   - Avoid vague steps like "verify that X works" — be specific about what to check and where
5. Priority: high = core functionality, medium = UI/UX polish, low = edge cases
6. All ACs start with `"passes": false`

### Step 5: Initialize progress file
- Create `~/.claude/ralphs/<TICKET-ID>/progress.md` with:

```markdown
# Progress: <Ticket Title>

## Status: Not Started

## Completed
(none yet)

## Current
(not started)

## Remaining
<list all AC IDs>
```

### Step 6: Present summary
- Show the developer:
  - PRD location
  - Number of acceptance criteria by category
  - Key files that will be affected
  - Any ambiguities or questions about the requirements
- Suggest next steps:
  - **Supervised**: `~/.claude/scripts/ralph-once.sh <TICKET-ID>` (one AC at a time)
  - **Autonomous**: `~/.claude/scripts/ralph.sh <TICKET-ID> [iterations]` (AFK loop)
  - **Manual**: Read the PRD and implement yourself

## Important
- NEVER start implementing code in this phase
- NEVER modify any source files
- If the ticket API fails, ask the developer to paste the ticket description manually
- Keep ACs small and focused — prefer more ACs over fewer complex ones
- The JSON in acceptance criteria MUST be valid parseable JSON
