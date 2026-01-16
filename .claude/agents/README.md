# Claude Code Subagents

This directory contains **project-specific** subagents for this Xcode project.

Generic subagents (`code-simplifier`, `verify-app`) are available globally from `~/.claude/agents/`.

## Project-Specific Subagents

### `xcode-fixer`
**When to use:** When encountering Xcode project configuration issues
**What it does:** Diagnoses and fixes target membership problems, build settings, and project structure issues specific to this Xcode project.

**Usage:**
```
Run xcode-fixer to add the Shared files to the extension target
```

## Global Subagents

These are available to ALL your projects from `~/.claude/agents/`:

- **`code-simplifier`** - Run after implementation to remove complexity and over-engineering
- **`verify-app`** - Run before shipping to verify builds, tests, and runtime behavior

## How Subagents Work

- Subagents run in their own context with dedicated focus
- They have access to specific tools (defined in their frontmatter)
- Claude Code automatically detects when to use them based on your request
- Each subagent maintains its own conversation thread

## Creating New Subagents

1. Create a new `.md` file in this directory
2. Add YAML frontmatter with name, description, model, and tools
3. Write the system prompt below the frontmatter
4. Claude Code will automatically detect and load it

Example structure:
```markdown
---
name: my-subagent
description: Brief description of when to use this agent
model: sonnet
tools: Read, Edit, Bash
---

System prompt for the subagent goes here...
```

## References

- [Claude Code Subagent Documentation](https://code.claude.com/docs/en/sub-agents)
- [Boris Cherny's Workflow Thread](https://x.com/bcherny/status/2007179832300581177)
- [Awesome Claude Code Subagents](https://github.com/VoltAgent/awesome-claude-code-subagents)

## Tips

- Use subagents for repeatable, focused tasks
- Keep subagent prompts specific and action-oriented
- Subagents work best when they have a clear mandate
- Check into version control to share with your team
