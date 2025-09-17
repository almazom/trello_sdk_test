# Trello API Quick Start

This project uses the Trello REST API directly while we evaluate CLI options. Follow these steps to get up and running with the sample scripts and curl commands.

## 1. Collect Credentials

1. Visit <https://trello.com/app-key> while logged into Trello.
2. Copy your personal **API key** (32 hexadecimal characters).
3. Click the **generate a token** link on the same page and authorize access. Copy the full token value that Trello returns.
4. Treat the key and token like passwords. They grant everything you can do inside Trello.

## 2. Save Them in `.env`

Create a local `.env` file at the repository root:

```bash
TRELLO_API_KEY=your_api_key_here
TRELLO_TOKEN=your_token_here
```

Keep `.env` out of version control. Run `echo '.env' >> .gitignore` if it is not already ignored.

## 3. Load the Environment

Before running scripts or commands, load the variables into your shell session:

```bash
export $(grep -v '^#' .env | xargs)
```

Verify that the variables are present:

```bash
echo "$TRELLO_API_KEY"
echo "${TRELLO_TOKEN:0:6}..."
```

## 4. Smoke Test with curl

List your accessible boards to confirm the key/token pair works:

```bash
curl "https://api.trello.com/1/members/me/boards?key=$TRELLO_API_KEY&token=$TRELLO_TOKEN"
```

You should see JSON describing your boards. If Trello returns `invalid key` or `invalid token`, double-check the values in `.env`.

## 5. Use `trello_manager.sh`

The `scripts/trello_manager.sh` helper wraps common API operations:

```bash
./scripts/trello_manager.sh --help
```

Example flows:

- List boards you can access:
  ```bash
  ./scripts/trello_manager.sh list-boards
  ```
- Inspect lists on a board:
  ```bash
  ./scripts/trello_manager.sh list-lists <board_id>
  ```
- Create a card with an optional description:
  ```bash
  ./scripts/trello_manager.sh create-card <list_id> "Recalculate Q4 forecast" "Include ARR + Talha data sources"
  ```
- Move and archive cards as work progresses:
  ```bash
  ./scripts/trello_manager.sh move-card <card_id> <target_list_id>
  ./scripts/trello_manager.sh archive-card <card_id>
  ```
- Comment on a card from the terminal:
  ```bash
  ./scripts/trello_manager.sh add-comment <card_id> "Ready for review."
  ```
- Manage labels directly from the CLI:
  ```bash
  ./scripts/trello_manager.sh create-label "QA Ready" green
  ./scripts/trello_manager.sh add-label <card_id> <label_id>
  ./scripts/trello_manager.sh list-card-labels <card_id>
  ./scripts/trello_manager.sh remove-label <card_id> <label_id>
  ```

Each command prints the JSON response from Trello so you can chain additional tooling (for example `| jq`).

## 6. Next Steps

- Validate remaining Trello workflows with the helper script.
- Capture any missing features that may require a richer CLI such as `@trello-cli/cli`.
- Rotate tokens regularly and revoke unused ones via <https://trello.com/app-key>.
