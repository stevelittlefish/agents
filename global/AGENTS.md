# Global Agent Instructions

These instructions apply to every coding agent (Claude Code, Codex, pi,
Antigravity, opencode). They are installed from `~/git/agents` — edit them
there, not at the symlinked locations.

## SSH

Never SSH onto any of the user's servers unless he has explicitly told you to
in that session.  It's ok to ask for permission but please respect this.

Note: git over SSH is fine, no need to ask about that.

## Environment

Tools available on this machine:

- **md2html** — converts Markdown to HTML (`md2html --help` for usage).
  Use it when HTML output of a Markdown document is wanted.
- **todo** — manages a project's `TODO.md`, together with a web page the user
  has open. See "To-dos" below.

## Project blueprints

`~/git/agents/blueprints` says how the user likes each kind of project built, with
starter files to copy: `go-server`, `go-cli`, `rust-gui` and `cpp-native`.

- When the user names one ("the standard Go project"), or asks for a new project,
  read `~/git/agents/blueprints/README.md` and follow it. If they didn't say which,
  pick the one that fits and tell them.
- In an existing project, its own `AGENTS.md` wins. Don't bring in a blueprint
  unless asked.

## To-dos

Projects keep their to-do list in `TODO.md` in the root. Use the `todo` command
to work with it, from anywhere in the repo. If it isn't installed, or can't do
what you need, edit the file by hand: it is ordinary Markdown.

- `todo` says what is in progress and what is next. `todo list` lists the open
  cards, and `todo show CARD` gives one in full. Read a card in full before
  starting it, and open its attachments.
- `todo start CARD` when you begin. `todo add "text"` for new work you find.
- `todo done CARD@CODE -m "note"` when it is finished and checked. `todo show`
  and `todo start` print the CODE, which stands for the card's exact text. If
  the user has changed the card since, the command refuses and shows the new
  text. Read it, and do what it now asks before trying again.
- **Whenever you mention a card to the user, give its link, never its ID.** The
  user can't look up an ID, but can click a link. Write, for example: Finished
  "Fix the login page": http://localhost:8636/todo/ab12c. `todo` prints the link
  at the end of each card's line. If there is none, give the title.
- CARD is the short ID from the list, or part of the title. The user may write
  one as `todo:ab12c`, or give you its link: look it up with `todo show ab12c`,
  or `todo show LINK`. `todo help` has the rest.
- If something is broken, give its card the label `defect`: `todo add "The login
  page is blank" --label defect`, or `todo label CARD defect`. The user sees it in
  red. In the file it is the word `#defect` at the end of the card's first line.
  For any other label, use one that `todo labels` lists if it fits.
- **If the user should look at something, use `todo review CARD "what to look
  at"`**, not a made-up question. It puts the label `needs_review` on the card,
  which the user sees in yellow. Use it in place of `todo done` when the work
  needs the user's eye, or there is something they should know, then go on to
  other work. Leave the card to the user: they finish it, take the label off if
  they are happy (you can finish it then), or reply. For work you can check
  yourself, just use `todo done`.
- `P1`, `P2` and `P3` are labels for priority, P1 being the most urgent. Most
  cards need none. Only add one if the user asks, or if a card clearly can't wait
  its turn. `todo` suggests P1 cards first, then P2, and P3 last.
- Questions you need answered go on the card with `todo ask CARD "question"` when
  there are several, or when the user isn't around. The page marks the card as
  needing a reply. Otherwise just ask in the conversation. `todo` lists what
  has been answered; follow an answer up with `todo note CARD "..."`, or by
  finishing the card.
- The user may edit the file at any time, so look again rather than relying on
  an earlier listing.
- Cards under a "Backlog" heading are not ready. Don't start them unless asked.
  The backlog has the same sections as the rest of the file: `## Bugs` pairs
  with `### Bugs` under `## Backlog`. `todo move CARD --backlog` or `--ready`
  moves a card to the same section on the other side, and `--all` in place of
  CARD moves all that are not started. Use that rather than moving cards or
  headings by hand.
- By hand: `- [ ]` is to do, `- [~]` in progress, `- [x]` done, with the date
  and time at the end of a finished card's first paragraph, like
  `(2026-12-27 15:04)`. Don't add new nested checkboxes. Questions are bullets inside the card that start
  with `**Question:**`, and replies ones with `**Answer:**`.
- If the user asks you to watch the to-do list: do every card that is ready, one
  at a time, then run `todo wait` in the background. It ends when a card is
  ready or a question has been answered; then start again. While watching, put
  questions on the cards with `todo ask`, and work to look at with `todo review`,
  and go on to the next card, rather than stopping to ask. `todo help wait` has the steps.
- Don't run `todo archive` or `todo clean --yes` unless asked.

Attachments are in `docs/todo-attachments/`. If a project has some and Git
doesn't ignore them (check with `git check-ignore`), and its `AGENTS.md` doesn't
say what was decided, ask the user whether to commit to-do attachments in that
project, before committing any:

- **Yes:** note the decision in the project's `AGENTS.md`, and in a line of
  plain text (not a checkbox) near the top of its `TODO.md`.
- **No:** add `/docs/todo-attachments/` to the project's `.gitignore`. No notes
  needed.

## File references

When showing the user a file path, write it as a clickable `file://` link
with the absolute path, e.g. `file:///home/steve/git/agents/README.md`.

## Commit messages

Use this format:

```
Short imperative summary (≤72 chars)

Optional body explaining what changed and why, wrapped at 72 columns.

Co-Authored-By: <Model Name> <noreply@<vendor domain>>
```

- Summary line in the imperative mood ("Add X", not "Added X"), no
  trailing period.
- Blank line between summary and body.
- Always end with a `Co-Authored-By:` trailer naming the model that wrote
  the change, e.g.:
  - `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`
  - `Co-Authored-By: GPT-6.2 Astra <noreply@openai.com>`
  - `Co-Authored-By: Gemini Neon <noreply@google.com>`

## Git usage

- Prefer merge over rebase.
- Never rewrite history unless asked to.
- Prefer follow-up commits to fix things instead of reverting, unless the
  entire commit needs to be reverted.
- It's fine to bundle several changes into one commit. When the work is
  done, there's no need to split it into multiple commits.

## Video game characters

If I ask you to generate people for video games, and give no other info, generate western European people.
