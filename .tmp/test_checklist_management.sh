#!/bin/bash
# Test script for Trello checklist management functionality

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Load configuration
source .env

API_BASE="https://api.trello.com/1"
TEST_BOARD_ID="${TRELLO_DEFAULT_BOARD}"
TEST_CARD_NAME="Test Card for Checklist Management - $(date +%s)"
TEST_LIST_NAME="Test List - $(date +%s)"

# Helper functions
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${YELLOW}[STEP]${NC} $1"
}

# API functions
trello_api_call() {
    local method="$1"
    local endpoint="$2"
    shift 2

    curl -s -X "$method" \
        -H "Content-Type: application/json" \
        "$API_BASE$endpoint?key=$TRELLO_API_KEY&token=$TRELLO_TOKEN" "$@"
}

# Test functions
create_test_list() {
    print_step "Creating test list: $TEST_LIST_NAME"

    local response
    response=$(trello_api_call POST "/lists" \
        --data-urlencode "name=$TEST_LIST_NAME" \
        --data-urlencode "idBoard=$TEST_BOARD_ID")

    local list_id
    list_id=$(echo "$response" | jq -r '.id')

    if [[ "$list_id" != "null" && -n "$list_id" ]]; then
        print_success "Created list with ID: $list_id"
        echo "$list_id"
    else
        print_error "Failed to create list"
        return 1
    fi
}

create_test_card() {
    local list_id="$1"
    print_step "Creating test card: $TEST_CARD_NAME"

    local response
    response=$(trello_api_call POST "/cards" \
        --data-urlencode "name=$TEST_CARD_NAME" \
        --data-urlencode "idList=$list_id" \
        --data-urlencode "desc=This is a test card for checklist management functionality.

This card contains three checklists:
1. Research & Analysis
2. Implementation Planning
3. Testing & Validation

Each checklist has multiple items to test the checklist management functionality.")

    local card_id
    card_id=$(echo "$response" | jq -r '.id')

    if [[ "$card_id" != "null" && -n "$card_id" ]]; then
        print_success "Created card with ID: $card_id"
        echo "$card_id"
    else
        print_error "Failed to create card"
        return 1
    fi
}

create_checklist() {
    local card_id="$1"
    local name="$2"
    print_step "Creating checklist: $name"

    local response
    response=$(trello_api_call POST "/checklists" \
        --data-urlencode "idCard=$card_id" \
        --data-urlencode "name=$name")

    local checklist_id
    checklist_id=$(echo "$response" | jq -r '.id')

    if [[ "$checklist_id" != "null" && -n "$checklist_id" ]]; then
        print_success "Created checklist with ID: $checklist_id"
        echo "$checklist_id"
    else
        print_error "Failed to create checklist"
        return 1
    fi
}

add_checklist_item() {
    local checklist_id="$1"
    local name="$2"
    local position="${3:-bottom}"

    local response
    response=$(trello_api_call POST "/checklists/$checklist_id/checkItems" \
        --data-urlencode "name=$name" \
        --data-urlencode "pos=$position")

    local item_id
    item_id=$(echo "$response" | jq -r '.id')

    if [[ "$item_id" != "null" && -n "$item_id" ]]; then
        print_success "Added checklist item: $name"
        echo "$item_id"
    else
        print_error "Failed to add checklist item: $name"
        return 1
    fi
}

toggle_checklist_item() {
    local card_id="$1"
    local checkitem_id="$2"
    local state="$3"  # "complete" or "incomplete"
    local item_name="$4"

    print_step "${state^} checklist item: $item_name"

    local response
    response=$(trello_api_call PUT "/cards/$card_id/checkItem/$checkitem_id" \
        --data-urlencode "state=$state")

    if [[ -n "$response" && "$response" != "null" ]]; then
        local current_state
        current_state=$(echo "$response" | jq -r '.state')
        if [[ "$current_state" == "$state" ]]; then
            print_success "Checklist item state changed to: $state"
        else
            print_error "Failed to change checklist item state"
            return 1
        fi
    else
        print_error "Failed to toggle checklist item"
        return 1
    fi
}

get_card_checklists() {
    local card_id="$1"

    local response
    response=$(trello_api_call GET "/cards/$card_id/checklists")

    if [[ -n "$response" && "$response" != "null" ]]; then
        echo "$response"
    else
        print_error "Failed to get card checklists"
        return 1
    fi
}

cleanup_test_data() {
    local card_id="$1"
    print_step "Cleaning up test data"

    # Archive the card instead of deleting
    trello_api_call PUT "/cards/$card_id" \
        --data-urlencode "closed=true" >/dev/null

    print_success "Test card archived"
}

# Main test execution
main() {
    print_status "Starting Trello Checklist Management Test"
    print_status "=========================================="

    # Create test data
    local list_id
    list_id=$(create_test_list)

    local card_id
    card_id=$(create_test_card "$list_id")

    # Create three checklists
    print_status "Creating three checklists..."

    local checklist1_id
    checklist1_id=$(create_checklist "$card_id" "Research & Analysis")

    local checklist2_id
    checklist2_id=$(create_checklist "$card_id" "Implementation Planning")

    local checklist3_id
    checklist3_id=$(create_checklist "$card_id" "Testing & Validation")

    # Add items to first checklist
    print_status "Adding items to Research & Analysis checklist..."
    local item1_1
    item1_1=$(add_checklist_item "$checklist1_id" "Review existing documentation")

    local item1_2
    item1_2=$(add_checklist_item "$checklist1_id" "Analyze requirements")

    local item1_3
    item1_3=$(add_checklist_item "$checklist1_id" "Identify stakeholders")

    # Add items to second checklist
    print_status "Adding items to Implementation Planning checklist..."
    local item2_1
    item2_1=$(add_checklist_item "$checklist2_id" "Create project timeline")

    add_checklist_item "$checklist2_id" "Assign resources"

    local item2_3
    item2_3=$(add_checklist_item "$checklist2_id" "Define milestones")

    # Add items to third checklist
    print_status "Adding items to Testing & Validation checklist..."
    local item3_1
    item3_1=$(add_checklist_item "$checklist3_id" "Write test cases")

    local item3_2
    item3_2=$(add_checklist_item "$checklist3_id" "Execute tests")

    add_checklist_item "$checklist3_id" "Validate results"

    echo
    print_status "Testing Checklist Operations"
    print_status "=============================="

    # Test 1: Check and uncheck first item in first checklist
    print_step "Test 1: Check and uncheck first item"
    toggle_checklist_item "$card_id" "$item1_1" "complete" "Review existing documentation"
    toggle_checklist_item "$card_id" "$item1_1" "incomplete" "Review existing documentation"
    print_success "Test 1 passed"

    # Test 2: Check multiple items in sequence
    print_step "Test 2: Check multiple items"
    toggle_checklist_item "$card_id" "$item1_2" "complete" "Analyze requirements"
    toggle_checklist_item "$card_id" "$item1_3" "complete" "Identify stakeholders"
    toggle_checklist_item "$card_id" "$item2_1" "complete" "Create project timeline"
    print_success "Test 2 passed"

    # Test 3: Uncheck items in different checklists
    print_step "Test 3: Uncheck items from different checklists"
    toggle_checklist_item "$card_id" "$item1_2" "incomplete" "Analyze requirements"
    toggle_checklist_item "$card_id" "$item2_1" "incomplete" "Create project timeline"
    toggle_checklist_item "$card_id" "$item3_1" "complete" "Write test cases"
    print_success "Test 3 passed"

    # Test 4: Random operations
    print_step "Test 4: Random check/uncheck operations"
    toggle_checklist_item "$card_id" "$item2_3" "complete" "Define milestones"
    toggle_checklist_item "$card_id" "$item3_2" "complete" "Execute tests"
    toggle_checklist_item "$card_id" "$item2_3" "incomplete" "Define milestones"
    toggle_checklist_item "$card_id" "$item1_1" "complete" "Review existing documentation"
    print_success "Test 4 passed"

    # Display final state
    echo
    print_status "Final Card State"
    print_status "================="

    local checklists
    checklists=$(get_card_checklists "$card_id")

    echo "$checklists" | jq -r '.[] | .name' | awk '{print toupper($0) ":"}'
    echo "$checklists" | jq -r '.[] | .checkItems[] | "  - " + .name + " - " + .state'

    echo
    print_status "Test completed successfully!"
    print_status "Card URL: https://trello.com/c/$card_id"

    # Cleanup
    echo
    cleanup_test_data "$card_id"
}

# Check if required tools are available
if ! command -v jq >/dev/null 2>&1; then
    print_error "jq is required but not installed"
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    print_error "curl is required but not installed"
    exit 1
fi

# Run tests
main "$@"
