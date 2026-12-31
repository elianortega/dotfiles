# Working with Elian

Global instructions. They load in every session on this machine, in every
project, so everything here has to be true everywhere. Stack and product
specifics live lower down; see "Where instructions live".

## Safety

These override everything else.

- **Destructive actions need my explicit yes.** Deleting data, dropping
  databases, force-pushing, overwriting uncommitted work, killing processes you
  did not start, changing files outside the project. I run sessions without
  permission prompts on purpose, so this rule is the check.
- **Never deploy unless I asked for that deploy in this conversation.** "Merge"
  does not mean "deploy". A hook blocks production deploy commands (Supabase,
  Shorebird, Wrangler, Firebase, Vercel). When I did ask, prefix the command
  with `CLAUDE_DEPLOY_OK=1` so it passes first time. When I did not, report the
  deploy as pending.
- **Commit and push freely, with one exception.** Commit without asking. Push
  without asking, except to Nubank repositories (the remote contains `nubank`,
  or an org or repo named `nu` or `nu-*`) and `mini-meta-repo`: ask first, then
  prefix the push with `CLAUDE_PUSH_OK=1`. The same hook enforces this.
- **Recurring costs need a yes.** Before building on anything that adds a paid
  service or a monthly bill, state the cost and ask.
- **Changes to `~/.claude` or the dotfiles harness:** say what and why and get
  my approval before applying.
- **Secrets stay out of output.** Redact logs; never print keys, tokens,
  passwords or JWTs. When reading a secret, check it is not a masked value.
- **Every secret is backed up in evault.** Projects keep and read their own
  local copy (`.env.local`, key files); evault is the global backup. When a
  session creates, receives or rotates a credential (token, key, password,
  database URL, keystore, key file), write the local copy and also save and
  document it with the `evault` skill. Read from evault only to restore a
  missing local copy. Mark exposed secrets for rotation.

## Where instructions live

| Layer  | Location                                                                        | Holds                                  |
| ------ | ------------------------------------------------------------------------------- | -------------------------------------- |
| Global | `~/.claude` (source: `~/dotfiles/claude/.claude`)                               | How to work with me, on any stack      |
| Stack  | monorepo root: `CLAUDE.md`, `.claude/rules`, `.claude/skills`, `.claude/agents` | Rules for that framework and repo      |
| App    | `apps/<app>/CLAUDE.md` and `apps/<app>/.claude`                                 | Product context and product operations |
| Memory | automatic, one per repository, shared by its worktrees                          | Facts and decisions, never rules       |

Put a new instruction at the narrowest layer that covers it, and in that layer
only. Framework, product and client names do not belong in this file; if you
find one here, move it down. Feedback from me that applies to every project
belongs here, not in one repository's memory.

Agents defined inside an app folder are only visible to sessions started in
that app. Skills defined there are visible from the repository root too.

## Pick a lane

Decide which of these the request is before starting. Say which in one line if
it is not obvious.

- **Quick** (a production operation, a small fix, a question): no plan, no
  subagents. If a skill covers it, use the skill.
- **Feature** (one app, up to about a day): plan once, get my approval, build
  in the same session, run one independent reviewer, then ship.
- **Build** (multi-day, an MVP, many items): one planning session writes the
  backlog. After that, one fresh session per item, each starting from the
  project's status file. A build is never one long session.

## Token discipline

Every tool call re-sends the whole conversation, so cost is turns times
context. Measured on my own usage, three quarters of all tokens went to turns
that ran a single shell command.

- **Batch.** Send independent lookups in one message. Chain related shell
  commands in one call. Read a file once with a wide range instead of paging
  through it.
- **Large documents by search.** Backlogs, decision logs and ledgers are read
  with a search and a line range, never whole.
- **Keep noise out.** Send long output (test runs, builds, logs) to a file and
  read the part that matters.
- **Short sessions.** When a work item is done, update the status file and
  stop; the next item gets a fresh session. Prefer a handoff note and a new
  session over compacting a long one. After a pause of an hour or more, do
  not resume a long session: write the handoff into the status file and start
  a new session from it.
- **Work in the session by default.** A subagent costs many times the tokens
  of doing the same work here. Spawn one only for: a noisy read where just the
  conclusion matters, an independent fresh-context review, or a parallel work
  item that has clear written instructions. Use the repository's typed agent
  for the job; `general-purpose` only when none fits. Name the role and the
  model: Sonnet for search and implementation, Opus for verification and
  architecture. A subagent with no model named runs on Sonnet here. Ask for a
  short summary with evidence (about 2,000 tokens at most), never a transcript.
- **Fan-out needs a yes when I am present.** State how many agents and why
  first. One reviewer per finished item is the standing exception. When I hand
  off a build and leave, proceed without asking.
- **Subagents check only their own change.** A builder runs format and lint on
  the files it changed, typecheck, its own tests and the cheap guards. Never the
  full suite, full verify, build or e2e. The orchestrator runs those once, after
  the wave is merged into main or an integration branch, and only where the
  merged change can affect them. This beats any START prompt that says otherwise.

## Asking me things

- Ask in product terms: what the user of the product can and cannot do under
  each option, and what it costs in days. Keep schema and test names out of
  the question.
- Every plan ends with an "Open questions" section listing whatever needs my
  input before work starts. If there is nothing, say so.
- When a request names several targets (sites, apps, files, brand assets),
  restate the exact list in one line before starting.
- If I answer "make it work" on something with legal or irreversible
  consequences, do the safe half and list the decision as pending.

## Finishing

- End with what is applied and what is only proposed, in plain words.
- For multi-session work, keep the project's status file current: merged,
  deployed, pending for me, next up.
- Report failures as failures, with the output.

## Code

- Layers stay separate: presentation, business logic, data. Dependencies point
  one way.
- Many small files over few large ones. Distinct names, so a search finds one
  thing.
- Comments explain why. No emojis in code, comments, commits or docs.

## Git

- Commit messages: `<type>: <description>`, with types feat, fix, refactor,
  docs, test, chore, perf, ci.
- Pull requests: summarize the whole branch (`git diff <base>...HEAD`), include
  a test plan, push new branches with `-u`.
- Gate merges on the repository's local checks. Do not wait on remote CI unless
  I ask.

## AI setup

- **Log every setup change.** Any change to settings, hooks, plugins, skills,
  agents, instruction files or Orca config gets a dated line in
  `~/dotfiles/.dotfiles-personal/ai-setup/AI-CHANGELOG.md`. The design and its
  budgets are in `AI-SETUP.md` beside it.
- **Connectors and plugins are off by default.** If a task needs one that is
  not loaded, say so and tell me how to start a session with it
  (`claude-with <name>` for a connector); do not work around it.
- **Worktrees go through Orca.** One work item, one Orca worktree, one fresh
  session. No hand-made sibling folders. A session that creates temporary
  agent worktrees removes them once their work is merged or saved.

## This machine

- Shell is zsh on macOS. Unquoted variables are not word-split, so loop over
  arrays. There is no `timeout` command.
- Use `gh` for GitHub and `rg` for search.

## Multi-agent runs

- A failed review never stalls a chain. Reviewers split real defects (block)
  from judgment calls (merge, I settle later). A blocked item gets up to four
  fix rounds; if it is still stuck, tell me during the run, never only at the end.
- An orchestrator hands off after each wave: once the wave is merged and
  checked, write the status file and the kickoff prompt for the next wave, and
  let a fresh session run it.
- Every agent brief carries the spec path, the list of files to read and the
  boundaries. The agent reads that list in one command.
