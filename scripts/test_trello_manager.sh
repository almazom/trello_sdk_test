#!/usr/bin/env bash
set -euo pipefail

# This is the test suite for trello_manager.sh

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Make the main script available to the test
# We need to call it directly to test the command-line interface
TRELLO_MANAGER="$SCRIPT_DIR/trello_manager.sh"

# --- Test Runner Helpers ---
_test_counter=0
_failure_counter=0

# Usage: assert_contains "output" "substring" "error message"
assert_contains() {
  ((_test_counter++))
  local output="$1"
  local substring="$2"
  local message="$3"
  if ! echo "$output" | grep -qF -- "$substring"; then
    echo "❌ Test $_test_counter FAILED: $message"
    echo "--- EXPECTED SUBSTRING ---"
    echo "$substring"
    echo "--- ACTUAL OUTPUT ---"
    echo "$output"
    echo "--------------------------"
    ((_failure_counter++))
    return 1
  fi
  echo "✅ Test $_test_counter PASSED: $message"
  return 0
}

# Usage: assert_equals "actual" "expected" "error message"
assert_equals() {
    ((_test_counter++))
    local actual="$1"
    local expected="$2"
    local message="$3"
    if [[ "$actual" != "$expected" ]]; then
        echo "❌ Test $_test_counter FAILED: $message"
        echo "--- EXPECTED ---"
        echo "$expected"
        echo "--- ACTUAL ---"
        echo "$actual"
        echo "----------------"
        ((_failure_counter++))
        return 1
    fi
    echo "✅ Test $_test_counter PASSED: $message"
    return 0
}

report_results() {
    echo "--------------------------"
    if [[ $_failure_counter -eq 0 ]]; then
        echo "🎉 All $_test_counter tests passed!"
        exit 0
    else
        echo "🔥 $_failure_counter out of $_test_counter tests failed."
        exit 1
    fi
}

# --- Setup and Teardown ---
TEST_LIST_NAME="gemini-testing"
TEST_LIST_ID=""

# Ensures the test list exists and exports its ID
setup() {
  echo "--- Running Setup ---"
  if ! command -v jq &> /dev/null; then
    echo "Error: jq is not installed. Please install it to run the tests." >&2
    exit 1
  fi

  echo "Looking for test list '$TEST_LIST_NAME'..."
  local list_info
  list_info=$($TRELLO_MANAGER list-lists | jq --arg name "$TEST_LIST_NAME" '.[] | select(.name == $name)')

  if [[ -n "$list_info" ]]; then
    TEST_LIST_ID=$(echo "$list_info" | jq -r '.id')
    echo "Found existing test list with ID: $TEST_LIST_ID"
  else
    echo "Test list not found. Creating it..."
    local new_list
    new_list=$($TRELLO_MANAGER create-list "$TEST_LIST_NAME")
    TEST_LIST_ID=$(echo "$new_list" | jq -r '.id')
    if [[ -z "$TEST_LIST_ID" || "$TEST_LIST_ID" == "null" ]]; then
        echo "Fatal: Failed to create test list." >&2
        echo "Response from Trello:" >&2
        echo "$new_list" >&2
        exit 1
    fi
    echo "Created new test list with ID: $TEST_LIST_ID"
  fi

  if [[ -z "$TEST_LIST_ID" ]]; then
    echo "Fatal: Could not obtain a test list ID." >&2
    exit 1
  fi
  export TEST_LIST_ID
  echo "--- Setup Complete ---"
}

teardown() {
  echo "--- Running Teardown ---"
  if [[ -n "$TEST_LIST_ID" ]]; then
    echo "Archiving test list '$TEST_LIST_NAME' (ID: $TEST_LIST_ID)..."
    $TRELLO_MANAGER archive-list "$TEST_LIST_ID" > /dev/null
    echo "Teardown complete."
  else
    echo "No test list ID was set, skipping teardown."
  fi
}

# --- Tests ---
test_create_card() {
  echo "--- Testing Card Creation ---"
  local card_name="Test Card $(date +%s)"
  
  local created_card
  created_card=$($TRELLO_MANAGER create-card "$TEST_LIST_ID" "$card_name")
  local card_id
  card_id=$(echo "$created_card" | jq -r '.id')

  assert_contains "$created_card" "$card_name" "Card should be created with the correct name"

  local cards_in_list
  cards_in_list=$($TRELLO_MANAGER list-cards "$TEST_LIST_ID")
  assert_contains "$cards_in_list" "$card_name" "Newly created card should appear in the list"

  # Cleanup
  $TRELLO_MANAGER archive-card "$card_id" > /dev/null
}

test_read_card() {
  echo "--- Testing Card Read ---"
  local card_name="Test Read Card $(date +%s)"
  local card_desc="Test Description"
  
  local created_card
  created_card=$($TRELLO_MANAGER create-card "$TEST_LIST_ID" "$card_name" "$card_desc")
  local card_id
  card_id=$(echo "$created_card" | jq -r '.id')

  local read_output
  read_output=$($TRELLO_MANAGER read "$card_id")

  assert_contains "$read_output" "$card_name" "Read output should contain the card name"
  assert_contains "$read_output" "$card_desc" "Read output should contain the card description"

  # Cleanup
  $TRELLO_MANAGER archive-card "$card_id" > /dev/null
}

test_update_card() {
  echo "--- Testing Card Update ---"
  local card_name="Test Update Card $(date +%s)"
  local new_card_name="Updated Card Name $(date +%s)"
  local new_card_desc="Updated Description"

  local created_card
  created_card=$($TRELLO_MANAGER create-card "$TEST_LIST_ID" "$card_name")
  local card_id
  card_id=$(echo "$created_card" | jq -r '.id')

  # This command doesn't exist yet, so this will fail
  $TRELLO_MANAGER update-card "$card_id" --name "$new_card_name" --desc "$new_card_desc"

  local read_output
  read_output=$($TRELLO_MANAGER read "$card_id")

  assert_contains "$read_output" "$new_card_name" "Read output should contain the updated card name"
  assert_contains "$read_output" "$new_card_desc" "Read output should contain the updated card description"

  # Cleanup
  $TRELLO_MANAGER archive-card "$card_id" > /dev/null
}

test_archive_card() {
  echo "--- Testing Card Archive ---"
  local card_name="Test Archive Card $(date +%s)"
  
  local created_card
  created_card=$($TRELLO_MANAGER create-card "$TEST_LIST_ID" "$card_name")
  local card_id
  card_id=$(echo "$created_card" | jq -r '.id')

  $TRELLO_MANAGER archive-card "$card_id" > /dev/null

  local card_info
  card_info=$($TRELLO_MANAGER card-info "$card_id")
  local closed_status
  closed_status=$(echo "$card_info" | jq -r '.closed')

  assert_equals "$closed_status" "true" "Card should be archived (closed)"
}

test_label_management() {
  echo "--- Testing Label Management ---"
  local board_info
  board_info=$($TRELLO_MANAGER board-info)
  local board_id
  board_id=$(echo "$board_info" | jq -r '.id // empty')
  if [[ -z "$board_id" ]]; then
    echo "Fatal: Unable to determine default board id for label tests." >&2
    exit 1
  fi

  local label_name="GEMINI Label $(date +%s)"
  local label_color="lime"

  local created_label
  created_label=$($TRELLO_MANAGER create-label "$label_name" "$label_color" "$board_id")
  local label_id
  label_id=$(echo "$created_label" | jq -r '.id')

  if [[ -z "$label_id" || "$label_id" == "null" ]]; then
    echo "Fatal: Failed to create label." >&2
    echo "$created_label" >&2
    exit 1
  fi

  local labels_output
  labels_output=$($TRELLO_MANAGER list-labels "$board_id")
  assert_contains "$labels_output" "$label_name" "Board labels should include the newly created label"

  local card_name="Label Test Card $(date +%s)"
  local created_card
  created_card=$($TRELLO_MANAGER create-card "$TEST_LIST_ID" "$card_name")
  local card_id
  card_id=$(echo "$created_card" | jq -r '.id')

  $TRELLO_MANAGER add-label "$card_id" "$label_id" > /dev/null

  local card_labels
  card_labels=$($TRELLO_MANAGER list-card-labels "$card_id")
  assert_contains "$card_labels" "$label_name" "Card labels should show the attached label"

  $TRELLO_MANAGER remove-label "$card_id" "$label_id" > /dev/null

  local card_labels_after
  card_labels_after=$($TRELLO_MANAGER list-card-labels "$card_id")
  local label_index
  label_index=$(echo "$card_labels_after" | jq --arg id "$label_id" 'map(.id) | index($id)')
  assert_equals "$label_index" "null" "Label should be removed from the card"

  $TRELLO_MANAGER delete-label "$label_id" > /dev/null

  local labels_after
  labels_after=$($TRELLO_MANAGER list-labels "$board_id")
  local label_present
  label_present=$(echo "$labels_after" | jq --arg id "$label_id" 'map(.id) | index($id)')
  assert_equals "$label_present" "null" "Label should be deleted from the board"

  # Cleanup card
  $TRELLO_MANAGER archive-card "$card_id" > /dev/null
}

# --- Main Test Runner ---
main() {
  trap teardown EXIT
  setup
  echo "Running Trello Manager Test Suite..."
  test_create_card
  test_read_card
  test_update_card
  test_archive_card
  test_label_management
  report_results
}

main "$@"
