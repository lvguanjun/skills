---
name: mcp-deepwiki
description: Query DeepWiki for public GitHub repositories without cloning. Use when answering questions about an external open-source codebase, exploring a repo's architecture, or reading its DeepWiki docs.
---

Query public GitHub repositories (`owner/repo`) through DeepWiki's remote MCP via `mcporter`.

## Workflow

1. **Start with `ask_question`** for targeted codebase questions, architecture lookups, or cross-repo comparisons.
2. **Use `read_wiki_structure`** to map a repository's documentation topics before narrowing follow-up questions.
3. **Use `read_wiki_contents` only when full wiki text is needed.** Redirect stdout to `/tmp` and search it with `rg`, since full wikis routinely exceed 500 KB.

## Tools

### `ask_question`

AI-grounded Q&A over one or up to 10 public repositories. Pass `--timeout 120000` (and give the shell command at least 2 minutes) so synthesis finishes cleanly.

Single repo:
```bash
npx -y mcporter call https://mcp.deepwiki.com/mcp.ask_question \
  repoName:owner/repo \
  question:"Your question" \
  --output text --timeout 120000
```

Multiple repos (up to 10):
```bash
npx -y mcporter call https://mcp.deepwiki.com/mcp.ask_question \
  --args '{"repoName":["owner/repo1","owner/repo2"],"question":"Your question"}' \
  --output text --timeout 120000
```

### `read_wiki_structure`

List available documentation pages for a repository:
```bash
npx -y mcporter call https://mcp.deepwiki.com/mcp.read_wiki_structure \
  repoName:owner/repo \
  --output text --timeout 60000
```

### `read_wiki_contents`

Save the full wiki to disk before reading relevant sections:
```bash
npx -y mcporter call https://mcp.deepwiki.com/mcp.read_wiki_contents \
  repoName:owner/repo \
  --output text --timeout 60000 > /tmp/deepwiki-repo.md
```
