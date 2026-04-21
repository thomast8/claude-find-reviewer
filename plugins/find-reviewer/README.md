# find-reviewer

Claude Code command that ranks a repo's active contributors by their current capacity to review a new PR.

Auto-detects the current branch's PR. Accepts an optional PR number (`/find-reviewer 123`) or `--repo-only` for a general overview. Scoring is `min(load, fitness)` so an idle reviewer with no positive signals doesn't get recommended just for being free.

See the [top-level README](../../README.md) for install instructions and a full feature overview. The scoring formula, output format, and caveats live in [`commands/find-reviewer.md`](commands/find-reviewer.md) — that's the file Claude reads at invocation time.

## Layout

```
find-reviewer/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   └── find-reviewer.md     # Claude reads this
├── scripts/
│   ├── gather.sh            # resolves target, fans out signal queries, emits JSON
│   └── familiarity.sh       # pure jq over pre-built author-per-file cache
└── README.md
```

## Signals collected per candidate

| Field | Source | Cache TTL |
|---|---|---|
| `open_review_requests_total` | `gh search prs --review-requested=<login> --state=open` | 15 min |
| `authored_open_prs_total` | `gh search prs --author=<login> --state=open` | 15 min |
| `authored_open_drafts_total` | same, filtered to drafts | 15 min |
| `assigned_issues_total` | `gh search issues --assignee=<login> --state=open` | 15 min |
| `days_since_last_public_event` | `gh api users/<login>/events/public` | 15 min |
| `recent_reviews_in_repo_45d` | `gh search prs --reviewed-by=<login> --repo=<owner/repo> --merged-at=>=45d` | 15 min |
| `breadth_top_level_dirs_180d` | `gh api /repos/.../commits?author=<login>&since=180d` + local `git show --name-only` | 15 min |
| `familiarity` (PR mode) | `gh api /repos/.../commits?path=<file>&since=180d` + pure jq | immutable per (repo, PR head SHA) |
