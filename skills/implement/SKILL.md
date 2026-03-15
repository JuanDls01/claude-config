---
name: implement
description: Implement a planned ticket. Run in a fresh session for clean context.
user-invokable: true
---

# Phase 3: Implement

## Input
Ticket ID: $ARGUMENTS
If no argument, find the most recent ticket folder with an APPROVED plan.md

## Pre-flight Check
1. Read plan.md from ~/.claude/workflows/<project>/tickets/<TICKET-ID>/
2. Verify plan.md exists and is APPROVED
3. If not approved, tell developer to run /plan-ticket first
4. Check git status — working tree should be clean
5. If working tree is dirty, warn the developer

## Steps

### Step 1: Create branch
- Branch name from plan.md
- git checkout -b <branch-name>

### Step 2: Implement changes
- Follow the Implementation Steps from plan.md IN ORDER
- For each step:
  - Read the file(s) involved (only when needed, not all at once)
  - Make the changes described in the plan
  - After each file edit, hooks will auto-lint
  - Note any deviations from the plan in notes.md
- If a step requires a decision not covered in the plan:
  - ASK the developer, don't assume
  - Record the decision in notes.md

### Step 3: Write tests
- Follow the Test Strategy from plan.md
- Use project conventions:
  - Vitest + React Testing Library
  - `getByTestId` and `data-testid` for element selection
  - Co-locate tests in `__tests__/` directories
  - Follow patterns from nearest existing test files
- If the plan says "skip tests": note it in notes.md and move on

### Step 4: Verify
- Run: npm run lint (in the app directory)
- Run: npm run tsc (typecheck, if available)
- Run: npm run test:run (full test suite)
- If any check fails: fix it before proceeding
- If a fix requires plan deviation, note it in notes.md

### Step 5: Summary
- Present to the developer:
  - Files created/modified
  - Tests added
  - Any deviations from plan (with reasons)
  - Verification results (lint, types, tests)
- Ask: "Ready to ship? Run /ship to commit and create the MR."

## Important
- This should run in a FRESH SESSION for clean context
- Read plan.md first — it's the contract
- Don't read files you don't need yet (preserve context)
- If stuck on something, ask the developer rather than guessing
- NEVER deviate from the plan without asking