import json
import os
import sys

response = sys.stdin.read()
if not response:
    sys.exit("Failed to parse Trello response: Empty response from curl")

try:
    data = json.loads(response)
except json.JSONDecodeError as exc:
    sys.exit(f"Failed to parse Trello response: {exc}\nResponse was: {response}")

if isinstance(data, dict) and data.get("message"):
    msg_parts = [f"Trello error: {data['message']}"]
    if data.get("error"):
        msg_parts.append(f"Details: {data['error']}")
    print(". ".join(msg_parts))
    sys.exit(1)

name = (data.get("name") or os.environ.get("CARD_ORIGINAL") or "")
desc = (data.get("desc") or "").rstrip()
url = data.get("shortUrl") or os.environ.get("CARD_ORIGINAL") or ""

if name:
    print(name)
    print("-" * len(name))

if desc:
    print(desc)
else:
    print("[No description]")

if url:
    print()
    print(f"Link: {url}")
