#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$PROJECT_ROOT/.env"
API_BASE="https://api.trello.com/1"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

API_KEY="${TRELLO_API_KEY:-}"
API_TOKEN="${TRELLO_TOKEN:-}"
DEFAULT_BOARD_ID="${TRELLO_DEFAULT_BOARD:-}"

extract_card_id() {
  local input="${1:-}"
  if [[ -z "$input" ]]; then
    echo ""
    return
  fi
  if [[ "$input" =~ ^https?://trello\.com/c/([A-Za-z0-9]+)(/.*)?$ ]]; then
    echo "${BASH_REMATCH[1]}"
  else
    echo "$input"
  fi
}

print_help() {
  cat <<'USAGE'
Usage: trello_manager.sh <command> [args]

Commands:
  help                               Show this help message
  list-boards                        List boards accessible to the current token
  board-info [board_id]              Show metadata for a board (defaults to TRELLO_DEFAULT_BOARD)
  list-lists [board_id]              List open lists on a board (defaults to TRELLO_DEFAULT_BOARD)
  list-cards <list_id>               List open cards in a list
  create-card <list_id> <name> [desc]    Create a card in a list
  create-list <name> [board_id]        Create a list on a board
  archive-list <list_id>               Archive a list
  read|show|--read_card [--basic|--simple] <card_url_or_id>  Read card (default: full info with checklists and comments)
  add-comment <card_id> <comment>        Add a comment to a card
  move-card <card_id> <list_id>          Move a card to another list
  archive-card <card_id>                 Archive (close) a card
  reopen-card <card_id>                  Reopen a previously archived card
  update-card <card_id> [opts]         Update a card's name or description (--name, --desc)
  card-info|details <card_id>            Show detailed info for a card
                                    Use --full or --all to include checklists and comments
  list-board-members [board_id]          List members for a board (defaults to TRELLO_DEFAULT_BOARD)
  create-checklist <card_id> <name>      Create a checklist on a card
  add-checklist-item <checklist_id> <name> Add an item to a checklist
  list-labels [board_id]                List labels on a board (defaults to TRELLO_DEFAULT_BOARD)
  create-label <name> <color> [board_id] Create a label on a board
  delete-label <label_id>               Delete a label from the board
  add-label <card_id> <label_id>        Attach a label to a card
  remove-label <card_id> <label_id>     Remove a label from a card
  list-card-labels <card_id>            List labels currently on a card

Examples:
  # Read a card (default: full info with checklists and comments)
  trello_manager.sh read ZpTWAoTn
  trello_manager.sh show ZpTWAoTn
  trello_manager.sh --read_card https://trello.com/c/ZpTWAoTn

  # Get only basic card info (name + description)
  trello_manager.sh read --basic ZpTWAoTn
  trello_manager.sh show --simple ZpTWAoTn

  # Get detailed card information
  trello_manager.sh details ZpTWAoTn
  trello_manager.sh card-info ZpTWAoTn

  # Get complete card info with checklists and comments
  trello_manager.sh details --full ZpTWAoTn
  trello_manager.sh card-info --all ZpTWAoTn

  # Update a card
  trello_manager.sh update-card ZpTWAoTn --name "New name" --desc "New description"

  # Move a card between lists
  trello_manager.sh move-card ZpTWAoTn 68cac21408bd7fc7a05d4efe

  # Add a checklist to a card
  trello_manager.sh create-checklist ZpTWAoTn "Tasks"
  trello_manager.sh add-checklist-item <checklist_id> "Task 1"

All commands require `TRELLO_API_KEY` and `TRELLO_TOKEN` to be set, usually via `.env`.
USAGE
}

require_credentials() {
  if [[ -z "$API_KEY" || -z "$API_TOKEN" ]]; then
    echo "Error: TRELLO_API_KEY and TRELLO_TOKEN must be set (check $ENV_FILE)" >&2
    exit 1
  fi
}

trello_get() {
  require_credentials
  local endpoint="$1"; shift || true
  curl -sS --get "$API_BASE$endpoint" \
    --data-urlencode "key=$API_KEY" \
    --data-urlencode "token=$API_TOKEN" \
    "$@"
}


trello_post() {
  require_credentials
  local endpoint="$1"
  shift || true
  curl -sS -X POST "$API_BASE$endpoint" \
    --data-urlencode "key=$API_KEY" \
    --data-urlencode "token=$API_TOKEN" \
    "$@"
}

trello_put() {
  require_credentials
  local endpoint="$1"
  shift || true
  curl -sS -X PUT "$API_BASE$endpoint" \
    --data-urlencode "key=$API_KEY" \
    --data-urlencode "token=$API_TOKEN" \
    "$@"
}

trello_delete() {
  require_credentials
  local endpoint="$1"
  shift || true
  curl -sS -X DELETE "$API_BASE$endpoint" \
    --data-urlencode "key=$API_KEY" \
    --data-urlencode "token=$API_TOKEN" \
    "$@"
}

command_list_boards() {
  trello_get "/members/me/boards" \
    --data-urlencode "fields=name,url" \
    --data-urlencode "filter=open"
}

command_board_info() {
  local board_id="${1:-${DEFAULT_BOARD_ID}}"
  if [[ -z "$board_id" ]]; then
    echo "Usage: trello_manager.sh board-info <board_id>" >&2
    echo "       (or set TRELLO_DEFAULT_BOARD in .env)" >&2
    exit 1
  fi
  trello_get "/boards/$board_id" \
    --data-urlencode "fields=id,name,desc,url,dateLastActivity"
}

command_list_lists() {
  local board_id="${1:-${DEFAULT_BOARD_ID}}"
  if [[ -z "$board_id" ]]; then
    echo "Usage: trello_manager.sh list-lists <board_id>" >&2
    echo "       (or set TRELLO_DEFAULT_BOARD in .env)" >&2
    exit 1
  fi
  trello_get "/boards/$board_id/lists" \
    --data-urlencode "fields=name" \
    --data-urlencode "filter=open"
}

command_list_cards() {
  local list_id="${1:-}"
  if [[ -z "$list_id" ]]; then
    echo "Usage: trello_manager.sh list-cards <list_id>" >&2
    exit 1
  fi
  trello_get "/lists/$list_id/cards" \
    --data-urlencode "fields=name,shortUrl" \
    --data-urlencode "filter=open"
}

command_create_card() {
  local list_id="${1:-}" name="${2:-}" desc="${3:-}"
  if [[ -z "$list_id" || -z "$name" ]]; then
    echo "Usage: trello_manager.sh create-card <list_id> <name> [desc]" >&2
    exit 1
  fi
  trello_post "/cards" \
    --data-urlencode "idList=$list_id" \
    --data-urlencode "name=$name" \
    --data-urlencode "desc=$desc"
}

command_create_list() {
  local name="${1:-}"
  local board_id="${2:-${DEFAULT_BOARD_ID}}"
  if [[ -z "$name" || -z "$board_id" ]]; then
    echo "Usage: trello_manager.sh create-list <name> [board_id]" >&2
    echo "       (board_id defaults to TRELLO_DEFAULT_BOARD)" >&2
    exit 1
  fi
  trello_post "/lists" \
    --data-urlencode "name=$name" \
    --data-urlencode "idBoard=$board_id"
}

command_archive_list() {
  local list_id="${1:-}"
  if [[ -z "$list_id" ]]; then
    echo "Usage: trello_manager.sh archive-list <list_id>" >&2
    exit 1
  fi
  trello_put "/lists/$list_id" \
    --data-urlencode "closed=true"
}

command_add_comment() {
  local raw_card="${1:-}" comment="${2:-}"
  if [[ -z "$raw_card" || -z "$comment" ]]; then
    echo "Usage: trello_manager.sh add-comment <card_id> <comment>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_post "/cards/$card_id/actions/comments" \
    --data-urlencode "text=$comment"
}

command_move_card() {
  local raw_card="${1:-}" list_id="${2:-}"
  if [[ -z "$raw_card" || -z "$list_id" ]]; then
    echo "Usage: trello_manager.sh move-card <card_id> <list_id>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_put "/cards/$card_id" \
    --data-urlencode "idList=$list_id"
}

command_archive_card() {
  local raw_card="${1:-}"
  if [[ -z "$raw_card" ]]; then
    echo "Usage: trello_manager.sh archive-card <card_id>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_put "/cards/$card_id" \
    --data-urlencode "closed=true"
}

command_reopen_card() {
  local raw_card="${1:-}"
  if [[ -z "$raw_card" ]]; then
    echo "Usage: trello_manager.sh reopen-card <card_id>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_put "/cards/$card_id" \
    --data-urlencode "closed=false"
}

command_update_card() {
  local raw_card="${1:-}"
  if [[ -z "$raw_card" ]]; then
    echo "Usage: trello_manager.sh update-card <card_id> [--name <new_name>] [--desc <new_desc>]" >&2
    exit 1
  fi

  shift || true

  local card_id
  card_id="$(extract_card_id "$raw_card")"
  local new_name="" new_desc=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --name)
        if [[ $# -lt 2 ]]; then
          echo "Error: --name requires a value" >&2
          exit 1
        fi
        new_name="$2"
        shift 2
        ;;
      --desc)
        if [[ $# -lt 2 ]]; then
          echo "Error: --desc requires a value" >&2
          exit 1
        fi
        new_desc="$2"
        shift 2
        ;;
      *)
        echo "Unknown argument for update-card: $1" >&2
        exit 1
        ;;
    esac
  done

  if [[ -z "$new_name" && -z "$new_desc" ]]; then
    echo "Error: update-card requires at least one of --name or --desc" >&2
    exit 1
  fi

  local -a payload=()
  if [[ -n "$new_name" ]]; then
    payload+=(--data-urlencode "name=$new_name")
  fi
  if [[ -n "$new_desc" ]]; then
    payload+=(--data-urlencode "desc=$new_desc")
  fi

  trello_put "/cards/$card_id" "${payload[@]}"
}


command_card_info() {
  local raw_card="${1:-}" full=""
  if [[ "$raw_card" == "--full" || "$raw_card" == "--all" ]]; then
    full="true"
    raw_card="${2:-}"
  fi

  if [[ -z "$raw_card" ]]; then
    echo "Usage: trello_manager.sh card-info [--full|--all] <card_id>" >&2
    exit 1
  fi

  local card_id
  card_id="$(extract_card_id "$raw_card")"

  if [[ "$full" == "true" ]]; then
    # Get all card details including checklists and comments
    echo "=== CARD DETAILS ==="
    trello_get "/cards/$card_id" \
      --data-urlencode "fields=name,desc,shortUrl,dateLastActivity,idList,idBoard,closed,due,labels,url" \
      --data-urlencode "members=true" \
      --data-urlencode "member_fields=fullName,username" \
      --data-urlencode "attachments=true" \
      --data-urlencode "attachment_fields=name,url,date,mimeType" | python3 -m json.tool 2>/dev/null || cat

    echo
    echo "=== CHECKLISTS ==="
    trello_get "/cards/$card_id/checklists" | python3 -m json.tool 2>/dev/null || cat

    echo
    echo "=== COMMENTS AND ACTIONS ==="
    trello_get "/cards/$card_id/actions" \
      --data-urlencode "filter=commentCard,updateCard:idList" \
      --data-urlencode "memberCreator_fields=fullName,username" | python3 -m json.tool 2>/dev/null || cat
  else
    # Original behavior - basic card info
    trello_get "/cards/$card_id" \
      --data-urlencode "fields=name,desc,shortUrl,dateLastActivity,idList,idBoard,closed" \
      --data-urlencode "members=true" \
      --data-urlencode "member_fields=fullName,username"
  fi
}

command_read() {
  local raw_card="${1:-}" basic=""
  if [[ "$raw_card" == "--basic" || "$raw_card" == "--simple" ]]; then
    basic="true"
    raw_card="${2:-}"
  fi

  if [[ -z "$raw_card" ]]; then
    echo "Usage: trello_manager.sh read [--basic|--simple] <card_url_or_id>" >&2
    echo "       (default: full card info with checklists and comments)" >&2
    exit 1
  fi

  local card_id
  card_id="$(extract_card_id "$raw_card")"
  if [[ -z "$card_id" ]]; then
    echo "Error: Unable to extract card id from input '$raw_card'" >&2
    exit 1
  fi

  if [[ "$basic" == "true" ]]; then
    # Show only basic info (original behavior)
    trello_get "/cards/$card_id" \
      --data-urlencode "fields=name,desc,shortUrl,dateLastActivity" \
      --data-urlencode "members=false" | CARD_ORIGINAL="$raw_card" python3 "$SCRIPT_DIR/trello_card_parser.py"
  else
    # Default: show full card info
    echo "=== CARD DETAILS ==="
    trello_get "/cards/$card_id" \
      --data-urlencode "fields=name,desc,shortUrl,dateLastActivity,idList,idBoard,closed,due,labels,url" \
      --data-urlencode "members=true" \
      --data-urlencode "member_fields=fullName,username" \
      --data-urlencode "attachments=true" \
      --data-urlencode "attachment_fields=name,url,date,mimeType" | python3 -m json.tool 2>/dev/null || cat

    echo
    echo "=== CHECKLISTS ==="
    trello_get "/cards/$card_id/checklists" | python3 -m json.tool 2>/dev/null || cat

    echo
    echo "=== COMMENTS AND ACTIONS ==="
    trello_get "/cards/$card_id/actions" \
      --data-urlencode "filter=commentCard,updateCard:idList" \
      --data-urlencode "memberCreator_fields=fullName,username" | python3 -m json.tool 2>/dev/null || cat
  fi
}

command_create_checklist() {
  local raw_card="${1:-}" name="${2:-}"
  if [[ -z "$raw_card" || -z "$name" ]]; then
    echo "Usage: trello_manager.sh create-checklist <card_id> <name>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_post "/cards/$card_id/checklists" \
    --data-urlencode "name=$name"
}

command_add_checklist_item() {
  local checklist_id="${1:-}" name="${2:-}"
  if [[ -z "$checklist_id" || -z "$name" ]]; then
    echo "Usage: trello_manager.sh add-checklist-item <checklist_id> <name>" >&2
    exit 1
  fi
  trello_post "/checklists/$checklist_id/checkItems" \
    --data-urlencode "name=$name"
}

command_list_labels() {
  local board_id="${1:-${DEFAULT_BOARD_ID}}"
  if [[ -z "$board_id" ]]; then
    echo "Usage: trello_manager.sh list-labels <board_id>" >&2
    echo "       (or set TRELLO_DEFAULT_BOARD in .env)" >&2
    exit 1
  fi
  trello_get "/boards/$board_id/labels"
}

command_create_label() {
  local name="${1:-}" color="${2:-}" board_id="${3:-${DEFAULT_BOARD_ID}}"
  if [[ -z "$name" || -z "$color" || -z "$board_id" ]]; then
    echo "Usage: trello_manager.sh create-label <name> <color> [board_id]" >&2
    echo "       (board_id defaults to TRELLO_DEFAULT_BOARD)" >&2
    exit 1
  fi
  trello_post "/labels" \
    --data-urlencode "name=$name" \
    --data-urlencode "color=$color" \
    --data-urlencode "idBoard=$board_id"
}

command_delete_label() {
  local label_id="${1:-}"
  if [[ -z "$label_id" ]]; then
    echo "Usage: trello_manager.sh delete-label <label_id>" >&2
    exit 1
  fi
  trello_delete "/labels/$label_id"
}

command_add_label() {
  local raw_card="${1:-}" label_id="${2:-}"
  if [[ -z "$raw_card" || -z "$label_id" ]]; then
    echo "Usage: trello_manager.sh add-label <card_id> <label_id>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_post "/cards/$card_id/idLabels" \
    --data-urlencode "value=$label_id"
}

command_remove_label() {
  local raw_card="${1:-}" label_id="${2:-}"
  if [[ -z "$raw_card" || -z "$label_id" ]]; then
    echo "Usage: trello_manager.sh remove-label <card_id> <label_id>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_delete "/cards/$card_id/idLabels/$label_id"
}

command_list_card_labels() {
  local raw_card="${1:-}"
  if [[ -z "$raw_card" ]]; then
    echo "Usage: trello_manager.sh list-card-labels <card_id>" >&2
    exit 1
  fi
  local card_id
  card_id="$(extract_card_id "$raw_card")"
  trello_get "/cards/$card_id/labels"
}

command_list_board_members() {
  local board_id="${1:-${DEFAULT_BOARD_ID}}"
  if [[ -z "$board_id" ]]; then
    echo "Usage: trello_manager.sh list-board-members <board_id>" >&2
    echo "       (or set TRELLO_DEFAULT_BOARD in .env)" >&2
    exit 1
  fi
  trello_get "/boards/$board_id/members" \
    --data-urlencode "fields=fullName,username"
}

COMMAND="${1:-help}"
shift || true

case "$COMMAND" in
  help|-h|--help) print_help ;;
  list-boards) command_list_boards ;;
  board-info) command_board_info "$@" ;;
  list-lists) command_list_lists "$@" ;;
  list-cards) command_list_cards "$@" ;;
  create-card) command_create_card "$@" ;;
  create-list) command_create_list "$@" ;;
  archive-list) command_archive_list "$@" ;;
  read|show|--read_card) command_read "$@" ;;
  add-comment) command_add_comment "$@" ;;
  move-card) command_move_card "$@" ;;
  archive-card) command_archive_card "$@" ;;
  reopen-card) command_reopen_card "$@" ;;
  update-card) command_update_card "$@" ;;
  card-info|details) command_card_info "$@" ;;
  create-checklist) command_create_checklist "$@" ;;
  add-checklist-item) command_add_checklist_item "$@" ;;
  list-labels) command_list_labels "$@" ;;
  create-label) command_create_label "$@" ;;
  delete-label) command_delete_label "$@" ;;
  add-label) command_add_label "$@" ;;
  remove-label) command_remove_label "$@" ;;
  list-card-labels) command_list_card_labels "$@" ;;
  list-board-members) command_list_board_members "$@" ;;
  *)
    echo "Unknown command: $COMMAND" >&2
    echo "Run 'trello_manager.sh help' for usage." >&2
    exit 1
    ;;
esac
