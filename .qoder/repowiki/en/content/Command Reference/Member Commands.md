# Member Commands

<cite>
**Referenced Files in This Document**  
- [trello_manager.sh](file://scripts/trello_manager.sh)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Command Syntax and Parameters](#command-syntax-and-parameters)
3. [Data Flow and API Integration](#data-flow-and-api-integration)
4. [Board Context and Permissions](#board-context-and-permissions)
5. [Common Issues and Solutions](#common-issues-and-solutions)
6. [Practical Use Cases](#practical-use-cases)

## Introduction

The `list-board-members` command in the Trello SDK CLI provides functionality to retrieve member information from Trello boards. This command enables users to programmatically access team member details, facilitating integration with workflow automation, reporting tools, and collaboration systems. The implementation leverages the Trello REST API to fetch member data with proper authentication and parameter handling.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L500-L508)

## Command Syntax and Parameters

The `list-board-members` command follows a flexible syntax that supports both explicit board identification and default board resolution:

```bash
trello_manager.sh list-board-members [board_id]
```

The command accepts an optional `board_id` parameter. When no board ID is provided, the command automatically uses the value from the `TRELLO_DEFAULT_BOARD` environment variable, which is mapped to the `DEFAULT_BOARD_ID` variable in the script. This defaulting mechanism streamlines usage for teams that primarily work with a specific board.

The command implementation includes comprehensive input validation, providing clear usage instructions when required parameters are missing or invalid. Error messages guide users to either provide a board ID directly or configure the default board in their environment.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L500-L508)

## Data Flow and API Integration

The data flow for the `list-board-members` command follows a structured execution pattern from command invocation to API response:

```mermaid
sequenceDiagram
participant User as "User"
participant CLI as "trello_manager.sh"
participant API as "Trello API"
User->>CLI : Execute list-board-members [board_id]
CLI->>CLI : Resolve board_id (parameter or DEFAULT_BOARD_ID)
CLI->>CLI : Validate input and credentials
CLI->>API : GET /boards/{board_id}/members?fields=fullName,username
API-->>CLI : Return member array with specified fields
CLI-->>User : Output JSON response
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L500-L508)

The command utilizes the `trello_get` function to make authenticated requests to the Trello API endpoint `/boards/{board_id}/members`. The request includes a query parameter specifying the fields to return: `fullName` and `username`. This selective field retrieval optimizes response size and focuses on the most commonly needed member identification information.

Authentication is handled transparently through API key and token credentials loaded from the environment, ensuring secure access without requiring users to manage credentials in command invocations.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L500-L508)

## Board Context and Permissions

Member visibility is intrinsically tied to board context and user permissions. The `list-board-members` command can only retrieve members for boards to which the authenticated user has access. Board membership and permission levels determine the scope of visible members:

- **Admin/Owner**: Full access to all members and their details
- **Normal Member**: Access to members on boards they belong to
- **Observer/Restricted**: Limited access based on board permissions

The command's reliance on the `TRELLO_DEFAULT_BOARD` environment variable emphasizes the importance of proper configuration for seamless operation. Users must ensure their API credentials have sufficient permissions on the target board to avoid access errors.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L15)

## Common Issues and Solutions

### Insufficient Permissions
When the authenticated user lacks permission to access a board's member list, the API returns an authorization error. Solution:
- Verify the user account has membership on the target board
- Ensure the API token has appropriate scope and hasn't expired
- Confirm the board ID is correct and accessible

### Invalid Board ID
Using an incorrect or malformed board ID results in a resource not found error. Solution:
- Double-check the board ID format (typically 24-character alphanumeric)
- Use `list-boards` command to verify available boards and their IDs
- Ensure no typos in the board ID parameter

### Missing Default Configuration
When relying on `TRELLO_DEFAULT_BOARD` without proper environment setup, the command fails. Solution:
- Create a `.env` file with `TRELLO_DEFAULT_BOARD=your_board_id`
- Source the environment variables before command execution
- Alternatively, always specify the board ID explicitly

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L500-L508)

## Practical Use Cases

### Team Roster Generation
Automate the creation of team rosters by integrating member data into reporting scripts:

```bash
# Generate a simple team list
trello_manager.sh list-board-members | jq -r '.[] | "\(.fullName) (@\(.username))"'
```

### Workflow Automation
Incorporate member information into workflow automation by combining with other commands:

```bash
# Get members and assign tasks programmatically
MEMBERS=$(trello_manager.sh list-board-members "$BOARD_ID")
for member in $(echo "$MEMBERS" | jq -r '.[].id'); do
    # Assign cards or notifications based on member availability
    echo "Processing tasks for member: $member"
done
```

### Access Control Verification
Use the command to verify team composition before executing sensitive operations:

```bash
# Check if specific team members are on the board
EXPECTED_MEMBERS=("user1" "user2" "user3")
CURRENT_MEMBERS=$(trello_manager.sh list-board-members | jq -r '.[].username')

for user in "${EXPECTED_MEMBERS[@]}"; do
    if ! echo "$CURRENT_MEMBERS" | grep -q "$user"; then
        echo "Warning: Expected user $user not found on board"
    fi
done
```

These use cases demonstrate how the `list-board-members` command can be integrated into larger automation workflows, enabling dynamic team management and process validation.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L500-L508)