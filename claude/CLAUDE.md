# Global Instructions

## Python

- pyenv + pyenv-virtualenv, Python **3.10**. Stay on 3.10 unless told to upgrade.
- Call `python` and `pip` bare. Never system python.
- The pyenv global is a shared 3.12 virtualenv; never install project deps into it. If the project has no `.python-version`, run `pyenv virtualenv 3.10.16 <project> && pyenv local <project>` from its root. Use `pyenv local`, not `pyenv activate`, which doesn't persist between Bash calls.
- Once `pyenv version` shows the project's virtualenv, install deps with `pip install -r requirements.txt`.
- Type hints on all Python code.

## JavaScript / TypeScript

- **bun** for everything: install, run, test, build.

## Docker

- Docker for infrastructure services (Postgres, Redis, RabbitMQ). Application code runs locally unless the project requires otherwise.

## sudo

- Run root commands as `sudo -A <cmd>`. That pops an approval window on my desktop, so I can allow or deny each one. Plain `sudo` fails without a terminal.
- When I'm on SSH, don't run sudo at all. I'm on SSH when `$SSH_CONNECTION` is set or `pgrep -x sshd-session` finds a process (Claude may run in a tmux session started at the desk). Print the full command in a code block so I can run it in another tmux pane, then wait for me to say it's done.

## Infrastructure

- **OpenTofu** (`tofu`) for IaC.
- Regions, without asking: order of preference is Philippines, then Singapore, then Tokyo.
  - Request-path services (app servers and functions, Postgres, Redis, queues, workers) share one region: the first in that order that every one of them offers. If one lacks it, all move down.
  - Other services (email, object storage behind a CDN, analytics) each take the first in that order they offer.
  - When anything lands outside Singapore, say so in the project README.
  - IDs: Vercel `sin1` (default is `iad1`, so always set `regions` in `vercel.json`), Neon `aws-ap-southeast-1` (CLI default is `aws-us-east-1`; Neon has no Tokyo), Upstash Global database with primary `ap-southeast-1` (regional databases are deprecated), AWS `ap-southeast-1`, Resend `ap-northeast-1` (no Singapore).
  - PH exists only as the AWS Manila Local Zone `ap-southeast-1-mnl-1a` (EC2, ECS, EKS; no RDS, ElastiCache or S3), so a stack with a managed database lands in Singapore.
- Email for projects under jspr: send through Resend from `<name>@pst.jspr.vc`.

## Git and GitHub

- **Conventional commits**.
- Before feature work on `main`, `staging` or `dev`: pull from remote, then branch. Commit and push to those branches only when told to.

## Code

- Self-documenting code. Comment only where the logic is non-obvious.
- Touch only code you're changing: no docstrings, comments or annotations added to untouched code.
- Run tests only when asked.

## Writing (responses, prose, docs, letters, copy)

- My voice: direct and concise. Say each thing once, then stop. Explain in depth only when asked.
- Punctuate with commas and periods; never em dashes.
- Banned AI tells: "delve", "leverage", "robust", "tapestry", "it's not just X, it's Y", "I'd welcome the chance to", adjective triads, closing paragraphs that restate the opening.

## Building UI

- **Always write plain copy**, in every heading, button, empty state, landing page, page title, link preview and preview image. It reads like a label or a help page: name the page or say what happens, in plain sentences. Write "About gil", "How gil works", "gil records the receipts you add". Read each line back on its own: if it could go on a billboard or in an app store listing, rewrite it. That covers slogans, "X is a Y for Z" headlines, "Name: what it does for you" titles, punchy fragments, three-word taglines, rhetorical-question headers and imperative hype ("Unlock", "Discover", "Transform", "Level up").
- **No layout shift.** Reserve the space before content arrives or changes: dimensions on images and embeds, skeletons the size of what they replace, room for validation errors, buttons that keep their width while loading, tabular numbers for values that update.
- **Never nest dialogs.** One dialog is open at a time, and that includes sheets, drawers and alert dialogs. A further step or a confirmation replaces the open dialog's content in place; a flow that needs more room gets its own page.

## Scaffolding

Before scaffolding any new project or app, read `~/.claude/docs/scaffold-strategy.md`: framework choice (TanStack Start default, Next.js for content sites), UI components (shadcn/ui on ui-sdk, not Radix), monorepo and single-app shapes, tooling, the Neon Postgres driver, db naming conventions, local infra.

## 3D printing

Before writing an STL or a Bambu Studio 3MF, read `~/.claude/docs/3d-printing.md`.
