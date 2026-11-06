#!/usr/bin/env python3
# Block psql commands that run a session-level SET against a shared database.
#
# Supabase's 6543 pooler is in transaction mode: server connections are shared
# between clients, so `set default_transaction_read_only=on` sticks to whichever
# connection the client landed on and every later write routed there fails.
# Staging was poisoned this way three times on 2026-10-13. `begin read only`
# and `SET LOCAL` die with their transaction, so they are allowed.
import json, re, sys

command = json.load(sys.stdin).get("tool_input", {}).get("command", "")

uses_psql = re.search(r"\b(psql|pgcli)\b", command)
session_set = re.search(
    r"(?i)(?:^|[;\"'\s(])set\s+(?!local\b)(?:session\s+)?(?:characteristics\b|role\b|authorization\b|time\s+zone\b|[a-z_][a-z0-9_.]*\s*(?:=|\bto\b))",
    command,
)
local_only = re.search(r"(localhost|127\.0\.0\.1|:54322\b)", command) and not re.search(
    r"(6543|pooler\.supabase|supabase\.co|\.env\.(staging|prod))", command
)

if uses_psql and session_set and not local_only:
    print(
        "Blocked: session-level SET through psql. On the Supabase pooler it sticks to a "
        "shared connection and breaks other clients' writes. Use "
        "`psql -c \"begin read only; <query>; commit;\"` or `SET LOCAL` inside a transaction.",
        file=sys.stderr,
    )
    sys.exit(2)
