#!/bin/sh
# Set up GitHub pull request artifacts on this Mac: the gh-pr-artifact extension
# and its agent skill. Then report, read-only, whether the GAP policy carries
# the pull request artifact rule.
# Safe to run twice. Never uses sudo, never stores a token, and never edits
# GAP's policy source or the files GAP publishes.

# Add common install folders without putting them ahead of the caller's PATH.
for dir in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do
  case ":$PATH:" in *":$dir:"*) ;; *) PATH="$PATH:$dir" ;; esac
done
export PATH

# The rule names the skill in backticks; single quotes keep the shell from running them.
# shellcheck disable=SC2016
RULE_KEY='`gh-pr-artifact`'
BACKUP_DIR="$HOME/.local/state/pr-artifacts-setup/backups"
SKILL_HOME="$HOME/.agents/skills/gh-pr-artifact"
STAMP="$(date +%Y%m%d-%H%M%S)"

DID=""
HAD=""
LEFT=""
did()  { DID="$DID
  - $1"; }
had()  { HAD="$HAD
  - $1"; }
left() { LEFT="$LEFT
  - $1"; }
stop() { printf 'Stopped: %s\n' "$1" >&2; exit 1; }
FAILED=0
problem() { left "$1"; FAILED=1; }

backed_up=""
backup() {
  src="$1"
  [ -f "$src" ] || return 0
  case " $backed_up " in *" $src "*) return 0 ;; esac
  mkdir -p "$BACKUP_DIR"
  name="$(printf '%s' "$src" | sed 's|^/||; s|/|_|g')"
  cp -p "$src" "$BACKUP_DIR/$STAMP--$name" || stop "could not back up $src"
  backed_up="$backed_up $src"
  did "backed up $src"
}

# 1. Checks
command -v brew >/dev/null 2>&1 || stop "Homebrew is not installed. Install it from https://brew.sh and run this script again."
command -v gh >/dev/null 2>&1 || stop "GitHub CLI (gh) is not installed. Run: brew install gh"
gh skill --help >/dev/null 2>&1 || stop "This gh is too old for 'gh skill'. Run: brew upgrade gh"
gh auth status --hostname github.com >/dev/null 2>&1 || stop "gh is not signed in. Run: gh auth login"

# 2. Extension
if gh extension list 2>/dev/null | grep -q 'github/gh-pr-artifact'; then
  had "gh extension gh-pr-artifact"
else
  gh extension install github/gh-pr-artifact </dev/null >/dev/null 2>&1 || stop "could not install the gh-pr-artifact extension"
  did "installed gh extension github/gh-pr-artifact"
fi

# 3. Skill, for the agents found on this Mac
agents=""
for pair in .claude:claude-code .codex:codex .cursor:cursor .gemini:gemini-cli .config/opencode:opencode .copilot:github-copilot; do
  [ -d "$HOME/${pair%%:*}" ] && agents="$agents ${pair#*:}"
done

# With GAP, keep the old shortcut: a shared copy means GAP already placed the skill.
# Without GAP, that copy only proves the shared agents have it, so check each agent with gh.
if [ -f "$SKILL_HOME/SKILL.md" ] && command -v gap >/dev/null 2>&1 && [ -f "$HOME/.config/gap/gap.toml" ]; then
  had "skill gh-pr-artifact in $SKILL_HOME"
elif command -v gap >/dev/null 2>&1 && [ -f "$HOME/.config/gap/gap.toml" ] && [ -n "$agents" ]; then
  # GAP manages skills on this machine: it records the package and links agents to one copy.
  # Plain "gap add -g" can fail ("PromptScript does not support global skill installation"),
  # so name the agents explicitly.
  backup "$HOME/.config/gap/gap.toml"
  backup "$HOME/.config/gap/gap.lock"
  # shellcheck disable=SC2086
  if gap add -g github/gh-pr-artifact --skill gh-pr-artifact -a $agents -y </dev/null >/dev/null 2>&1 && [ -f "$SKILL_HOME/SKILL.md" ]; then
    did "installed skill gh-pr-artifact with GAP for:$agents"
  else
    problem "GAP could not install the skill. Run: gap add -g github/gh-pr-artifact --skill gh-pr-artifact -a$agents -y"
  fi
else
  # gh skill list prints one tab-separated row per skill and exits 0 even when the skill is missing.
  installed=""
  present=""
  for agent in universal $agents; do
    if ! listing="$(gh skill list --scope user --agent "$agent" </dev/null 2>/dev/null)"; then
      problem "Could not check whether $agent has the skill. Run: gh skill list --scope user --agent $agent"
    elif printf '%s\n' "$listing" | awk -F '\t' '$1 == "gh-pr-artifact" { found = 1 } END { exit !found }'; then
      present="$present $agent"
    elif [ "$agent" = claude-code ] && [ -f "$HOME/.claude/skills/gh-pr-artifact/SKILL.md" ]; then
      # gh skill list does not show the link this script makes for Claude, so accept it when SKILL.md opens.
      present="$present $agent"
    elif gh skill install github/gh-pr-artifact gh-pr-artifact --agent "$agent" --scope user </dev/null >/dev/null 2>&1; then
      installed="$installed $agent"
    else
      problem "Could not install the skill for $agent. Run: gh skill install github/gh-pr-artifact gh-pr-artifact --agent $agent --scope user"
    fi
  done
  [ -n "$installed" ] && did "installed skill gh-pr-artifact with gh skill for:$installed"
  [ -n "$present" ] && had "skill gh-pr-artifact for:$present"
fi

# Claude Code, and Grok through Claude compatibility, read ~/.claude/skills.
CLAUDE_LINK="$HOME/.claude/skills/gh-pr-artifact"
if [ -d "$HOME/.claude" ] && [ -f "$SKILL_HOME/SKILL.md" ]; then
  if [ -e "$CLAUDE_LINK" ] || [ -L "$CLAUDE_LINK" ]; then
    if [ ! -f "$CLAUDE_LINK/SKILL.md" ]; then
      problem "$CLAUDE_LINK is there, but SKILL.md does not open through it. Move it aside, then run this script again."
    fi
  elif mkdir -p "$HOME/.claude/skills" 2>/dev/null && ln -s "$SKILL_HOME" "$CLAUDE_LINK" 2>/dev/null && [ -f "$CLAUDE_LINK/SKILL.md" ]; then
    did "linked ~/.claude/skills/gh-pr-artifact to $SKILL_HOME"
  else
    problem "could not link ~/.claude/skills/gh-pr-artifact to $SKILL_HOME; check that ~/.claude/skills leads to a folder Claude can read, then run this script again"
  fi
fi

# 4. Read-only check: is the rule merged into GAP and published to the agents?
RULE_NOTE=""
GAP_REPO="$HOME/.gap/checkout"
if ! command -v gap >/dev/null 2>&1 || [ ! -d "$GAP_REPO/.git" ]; then
  RULE_NOTE="GAP is not installed here, so the shared rule was not checked."
elif ! command -v git >/dev/null 2>&1; then
  RULE_NOTE="git is not installed here, so the shared rule in GAP was not checked."
else
  upstream="$(git -C "$GAP_REPO" symbolic-ref --quiet refs/remotes/origin/HEAD 2>/dev/null)"
  [ -n "$upstream" ] || upstream="origin/master"
  if git -C "$GAP_REPO" show "$upstream:global/AGENTS.md" 2>/dev/null | grep -qF "$RULE_KEY"; then
    published=0
    missing=0
    for f in "$HOME/.claude/rules/global-agent-policy.md" "$HOME/.pi/agent/APPEND_SYSTEM.md" \
      "$HOME/.omp/agent/APPEND_SYSTEM.md" "$HOME/.codex/gap/global-agent-policy.md" \
      "$HOME/.cursor/rules/global-agent-policy.mdc" "$HOME/.empryo/EMPRYO.md" "$HOME/.jcode/prompt-overlay.md"; do
      [ -f "$f" ] || continue
      published=$((published + 1))
      grep -qF "$RULE_KEY" "$f" || missing=$((missing + 1))
    done
    if [ "$published" -gt 0 ] && [ "$missing" -eq 0 ]; then
      RULE_NOTE="The pull request artifact rule is merged in GAP ($upstream) and published to the $published agent policy files found here."
    else
      RULE_NOTE="The pull request artifact rule is merged in GAP ($upstream) but not in every agent policy file yet. Run: gap sync"
    fi
  else
    RULE_NOTE="The automatic rule isn't in GAP yet ($upstream as last fetched here). After it is merged, gap sync will bring it in."
  fi
fi

# 5. Summary
printf '\nPull request artifacts setup\n'
printf '\nDid:%s\n' "${DID:- nothing}"
printf '\nAlready in place:%s\n' "${HAD:- nothing}"
printf '\nLeft for you:%s\n' "${LEFT:- nothing}"
printf '\nShared rule: %s\n' "$RULE_NOTE"
printf '\nOnce per GitHub account: turn on Pull Request Artifacts under profile picture > Feature preview.\n'
exit "$FAILED"
