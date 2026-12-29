#!/usr/bin/env python3
"""Update the pinned Claude Desktop package from Anthropic's stable apt index."""
import json
import pathlib
import re
import urllib.request

url = "https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages"
request = urllib.request.Request(url, headers={"User-Agent": "claude-desktop-nix-updater"})
with urllib.request.urlopen(request, timeout=30) as response:
    index = response.read().decode()

package = None
for stanza in index.split("\n\n"):
    fields = {}
    for line in stanza.splitlines():
        if line and not line[0].isspace() and ": " in line:
            key, value = line.split(": ", 1)
            fields[key] = value
    if fields.get("Package") == "claude-desktop" and fields.get("Architecture") == "amd64":
        package = fields
        break

if package is None:
    raise SystemExit("Claude Desktop amd64 package was not found")
version = package.get("Version", "")
digest = package.get("SHA256", "")
if not re.fullmatch(r"[0-9]+(?:\.[0-9]+)+", version):
    raise SystemExit(f"Unexpected package version: {version}")
if not re.fullmatch(r"[0-9a-f]{64}", digest):
    raise SystemExit("A valid SHA-256 checksum was not found")

path = pathlib.Path(__file__).with_name("sources.json")
path.write_text(json.dumps({"version": version, "sha256": digest}, indent=2) + "\n")
print(f"Claude Desktop {version}")
