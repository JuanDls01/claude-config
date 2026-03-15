---
name: plan-ticket
description: Create an implementation plan from the explored ticket context
user-invokable: true
---

# Phase 2: Plan Implementation

## Input
Optional ticket ID: $ARGUMENTS
If no argument, find the most recent ticket folder in ~/.claude/workflows/

## Steps

### Step 1: Load context
- Read context.md and exploration.md from the ticket's artifact folder
- If files don't exist, tell the developer to run /ticket first

### Step 2: Create the plan
Write plan.md with this structure:

```
# Plan: [Ticket Title]

## Ticket
[Asana URL]

## Summary
[1-2 paragraphs: what this change does and why]

## Branch Name
feature/<descriptive-name> or fix/<descriptive-name>

## Files to Modify
For each file:
- **Path**: `src/...`
- **Changes**: What specifically changes
- **Reason**: Why this file needs to change

## Files to Create
For each new file:
- **Path**: `src/...`
- **Purpose**: What this file does
- **Pattern**: Which existing file to use as reference

## Implementation Steps
Ordered checklist:
1. [ ] Step description — files involved
2. [ ] Step description — files involved
...

## Test Strategy
- **Unit tests to write**: List specific test files and what they test
- **Existing tests to update**: List tests affected by changes
- **Skip tests**: If area has no test coverage, explain why skipping is acceptable

## Design Notes
- Colors, spacing, component structure from Figma (if applicable)
- Component hierarchy

## Edge Cases & Concerns
- Known edge cases to handle
- Potential issues or risks
- Questions for the developer (if any)

## Acceptance Criteria Checklist
- [ ] Criteria 1 (from ticket)
- [ ] Criteria 2
...
```

### Step 3: Present for approval
- Show the plan summary to the developer
- Ask: "Review the plan at [path to plan.md]. Approve, edit, or reject?"
- If approved: mark plan.md status as APPROVED
- If rejected: ask what to change, regenerate

### Step 4: Prepare for implementation
- Tell the developer:
  "Plan approved. To implement with clean context, start a new session:
   claude --resume  (or open a new session)
   Then run /implement <TICKET-ID>"

## Important
- NEVER start coding in this phase
- The plan is a contract — Phase 3 follows it exactly
- If the developer has questions, answer them before writing the plan
- If requirements are unclear, ASK — don't assume