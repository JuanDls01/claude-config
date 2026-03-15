---
name: ship
description: Commit changes and create a GitLab MR for the current ticket
user-invokable: true
---

# Phase 4: Ship

## Input
Optional ticket ID: $ARGUMENTS
If no argument, detect from current branch name or find most recent ticket

## Pre-flight Check
1. Verify we're on a feature/fix branch (not master/main)
2. Verify there are uncommitted changes (git status)
3. Read plan.md and context.md for commit message and MR description context

## Steps

### Step 1: Final verification
Run all checks sequentially. ALL must pass before proceeding:
1. npm run lint
2. TypeScript check (if project has tsc script)
3. npm run test:run

If any check fails:
- Fix the issue
- Re-run verification
- If the fix is non-trivial, ask the developer

### Step 2: Create commits
- Stage changes logically (group related files)
- Write conventional commit messages with emojis following project convention
- Examples:
  - feat: :sparkles: add wallet balance component
  - fix: :bug: resolve session timeout on login
  - test: :white_check_mark: add tests for wallet hook
  - refactor: :recycle: extract balance display logic
- CRITICAL: NEVER add "Co-Authored-By" lines. This is non-negotiable.

### Step 3: Push branch
- git push -u origin <branch-name>
- If push fails, report the error and ask the developer

### Step 4: Create MR
Use glab to create the merge request:

glab mr create \
  --title "<conventional title from ticket>" \
  --description "<structured description>" \
  --push

MR description structure:
```
## Summary
[From plan.md summary section]

## Changes
- [List of what changed and why]

## Ticket
[Asana URL from context.md]

## Test Plan
- [What was tested]
- [How to verify manually]

## Screenshots
[If UI changes, note that screenshots should be added manually]
```

### Step 5: Report
- Present the MR URL to the developer
- Summarize: branch name, commit count, MR title
- Remind about any manual steps (screenshots, Asana status update, etc.)

## Important
- NEVER commit with Co-Authored-By — this is enforced by hook AND by this instruction
- NEVER push to master/main
- If glab is not authenticated, guide the developer through `glab auth login`
- If tests fail, DO NOT skip them — fix or ask the developer