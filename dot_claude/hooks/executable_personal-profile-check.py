#!/usr/bin/env python3
import json, os, subprocess, sys

EMAIL = "peaske16180@gmail.com"
ORG_ID = "70c37b3e-669a-4dde-b974-745d0581dea8"

def block(reason):
    print("Personal Claude profile check blocked this prompt: " + reason + ". Restart with ~/.local/bin/claude-auto --resume.", file=sys.stderr)
    sys.exit(2)

def check(email, org_id):
    if email != EMAIL or org_id != ORG_ID:
        block("the signed-in account is not " + EMAIL + " / personal Max")

# The desktop app never sets CLAUDE_CONFIG_DIR and signs in with its own
# CLAUDE_CODE_OAUTH_TOKEN, which Claude Code strips from hook environments.
# It also exports the signed-in account, which does reach hooks, so check that.
if os.environ.get("CLAUDE_CODE_ENTRYPOINT") == "claude-desktop":
    if os.environ.get("CLAUDE_CONFIG_DIR", os.path.expanduser("~/.claude")) != os.path.expanduser("~/.claude"):
        block("the personal profile must be selected explicitly")
    if os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN"):
        block("an authentication override is present")
    check(os.environ.get("CLAUDE_CODE_USER_EMAIL"), os.environ.get("CLAUDE_CODE_ORGANIZATION_UUID"))
    sys.exit(0)

if os.environ.get("CLAUDE_CONFIG_DIR") != os.path.expanduser("~/.claude"):
    block("the personal profile must be selected explicitly")
if any(os.environ.get(key) for key in ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "CLAUDE_CODE_OAUTH_TOKEN")):
    block("an authentication override is present")
try:
    result = subprocess.run(["claude", "auth", "status", "--json"], capture_output=True, text=True, timeout=5)
    account = json.loads(result.stdout)
except (OSError, ValueError, subprocess.TimeoutExpired):
    block("account identity could not be verified")
if result.returncode or not account.get("loggedIn"):
    block("the signed-in account is not " + EMAIL + " / personal Max")
check(account.get("email"), account.get("orgId"))
