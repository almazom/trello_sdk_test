# Command Reference

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Board Operations](#board-operations)
3. [List Operations](#list-operations)
4. [Card Operations](#card-operations)
5. [Checklist Operations](#checklist-operations)
6. [Label Operations](#label-operations)
7. [Member Operations](#member-operations)
8. [Command Execution and API Integration](#command-execution-and-api-integration)
9. [Error Handling and Exit Codes](#error-handling-and-exit-codes)
10. [Common Issues and Solutions](#common-issues-and-solutions)
11. [Performance Considerations](#performance-considerations)

## Introduction
The Trello SDK provides a comprehensive command-line interface through the `trello_manager.sh` script, enabling automation and integration with Trello boards, lists, cards, and associated elements. This document details all available commands, organized by functional categories, with comprehensive information about syntax, parameters, usage patterns, and underlying API interactions. The command suite supports operations for managing boards, lists, cards, checklists, labels, and members, with consistent error handling and credential management. Commands interact with the Trello API v1 through curl requests, abstracting the HTTP complexity into simple command-line operations.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L50)

## Board Operations
The board operations category includes commands for retrieving information about Trello boards accessible to the authenticated user. These commands provide metadata about boards and their current state.

### list-boards
Retrieves a list of all open boards accessible to the authenticated user.

**Syntax**: `trello_manager.sh list-boards`

**Parameters**: None

**Output Format**: JSON array containing board objects with name and URL fields

**Usage Example**: 
```bash
trello_manager.sh list-boards
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L174)

### board-info
Displays detailed metadata for a specific board, including its ID, name, description, URL, and last activity date.

**Syntax**: `trello_manager.sh board-info [board_id]`

**Parameters**: 
- `board_id` (optional): The ID of the board to retrieve information for. If not provided, uses the `TRELLO_DEFAULT_BOARD` environment variable.

**Output Format**: JSON object with board metadata fields

**Usage Example**: 
```bash
trello_manager.sh board-info 5e8f9b1c4e2a2d3456789abc
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L176-L187)

## List Operations
List operations enable management of Trello lists within boards, including creation, retrieval, and archiving of lists.

### list-lists
Retrieves all open lists on a specified board.

**Syntax**: `trello_manager.sh list-lists [board_id]`

**Parameters**: 
- `board_id` (optional): The ID of the board to list lists from. If not provided, uses the `TRELLO_DEFAULT_BOARD` environment variable.

**Output Format**: JSON array of list objects containing name fields

**Usage Example**: 
```bash
trello_manager.sh list-lists 5e8f9b1c4e2a2d3456789abc
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L189-L200)

### create-list
Creates a new list on a specified board.

**Syntax**: `trello_manager.sh create-list <name> [board_id]`

**Parameters**: 
- `name` (required): The name for the new list
- `board_id` (optional): The ID of the board to create the list on. Defaults to `TRELLO_DEFAULT_BOARD`

**Output Format**: JSON object representing the created list

**Usage Example**: 
```bash
trello_manager.sh create-list "To Do" 5e8f9b1c4e2a2d3456789abc
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L202-L213)

### archive-list
Archives (closes) a specified list, removing it from the active board view.

**Syntax**: `trello_manager.sh archive-list <list_id>`

**Parameters**: 
- `list_id` (required): The ID of the list to archive

**Output Format**: JSON object representing the archived list

**Usage Example**: 
```bash
trello_manager.sh archive-list 6a7b8c9d0e1f2a3b4c5d6e7f
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L215-L226)

## Card Operations
Card operations form the core functionality of the Trello SDK, enabling comprehensive management of cards including creation, reading, updating, moving, and archiving.

### list-cards
Retrieves all open cards in a specified list.

**Syntax**: `trello_manager.sh list-cards <list_id>`

**Parameters**: 
- `list_id` (required): The ID of the list to retrieve cards from

**Output Format**: JSON array of card objects with name and shortUrl fields

**Usage Example**: 
```bash
trello_manager.sh list-cards 6a7b8c9d0e1f2a3b4c5d6e7f
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L174)

### create-card
Creates a new card in a specified list with an optional description.

**Syntax**: `trello_manager.sh create-card <list_id> <name> [desc]`

**Parameters**: 
- `list_id` (required): The ID of the list to create the card in
- `name` (required): The name/title of the card
- `desc` (optional): The description/content of the card

**Output Format**: JSON object representing the created card

**Usage Example**: 
```bash
trello_manager.sh create-card 6a7b8c9d0e1f2a3b4c5d6e7f "Implement feature" "Detailed implementation notes"
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L202-L213)

### read/show/--read_card
Reads card information with different output formats based on options.

**Syntax**: `trello_manager.sh read [--basic|--simple] <card_url_or_id>`

**Parameters**: 
- `--basic` or `--simple` (optional): Returns only basic card information (name and description)
- `card_url_or_id` (required): The card ID or full Trello URL to read

**Output Format**: 
- Basic mode: Formatted text with name, description, and URL
- Default mode: JSON with complete card details, checklists, and comments

**Usage Example**: 
```bash
trello_manager.sh read --basic ZpTWAoTn
trello_manager.sh show https://trello.com/c/ZpTWAoTn
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)

### card-info/details
Retrieves detailed information about a card with optional comprehensive data.

**Syntax**: `trello_manager.sh card-info [--full|--all] <card_id>`

**Parameters**: 
- `--full` or `--all` (optional): Includes complete card details with checklists and comments
- `card_id` (required): The ID of the card to retrieve information for

**Output Format**: 
- Basic mode: JSON with basic card information
- Full mode: Three-section output with CARD DETAILS, CHECKLISTS, and COMMENTS AND ACTIONS

**Usage Example**: 
```bash
trello_manager.sh details ZpTWAoTn --full
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L330-L366)

### add-comment
Adds a comment to a specified card.

**Syntax**: `trello_manager.sh add-comment <card_id> <comment>`

**Parameters**: 
- `card_id` (required): The ID of the card to comment on
- `comment` (required): The text content of the comment

**Output Format**: JSON object representing the created comment action

**Usage Example**: 
```bash
trello_manager.sh add-comment ZpTWAoTn "This task requires additional review"
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L215-L226)

### move-card
Moves a card from its current list to a different list.

**Syntax**: `trello_manager.sh move-card <card_id> <list_id>`

**Parameters**: 
- `card_id` (required): The ID of the card to move
- `list_id` (required): The ID of the destination list

**Output Format**: JSON object representing the updated card

**Usage Example**: 
```bash
trello_manager.sh move-card ZpTWAoTn 68cac21408bd7fc7a05d4efe
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L228-L239)

### archive-card
Archives (closes) a specified card.

**Syntax**: `trello_manager.sh archive-card <card_id>`

**Parameters**: 
- `card_id` (required): The ID of the card to archive

**Output Format**: JSON object representing the archived card

**Usage Example**: 
```bash
trello_manager.sh archive-card ZpTWAoTn
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L241-L252)

### reopen-card
Reopens a previously archived card.

**Syntax**: `trello_manager.sh reopen-card <card_id>`

**Parameters**: 
- `card_id` (required): The ID of the card to reopen

**Output Format**: JSON object representing the reopened card

**Usage Example**: 
```bash
trello_manager.sh reopen-card ZpTWAoTn
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L254-L265)

### update-card
Updates the name and/or description of a specified card.

**Syntax**: `trello_manager.sh update-card <card_id> [--name <new_name>] [--desc <new_desc>]`

**Parameters**: 
- `card_id` (required): The ID of the card to update
- `--name` (optional): New name for the card
- `--desc` (optional): New description for the card

**Output Format**: JSON object representing the updated card

**Usage Example**: 
```bash
trello_manager.sh update-card ZpTWAoTn --name "Updated Task" --desc "Revised description"
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L270-L331)

## Checklist Operations
Checklist operations allow for the creation and management of checklists on Trello cards.

### create-checklist
Creates a new checklist on a specified card.

**Syntax**: `trello_manager.sh create-checklist <card_id> <name>`

**Parameters**: 
- `card_id` (required): The ID of the card to add the checklist to
- `name` (required): The name/title of the checklist

**Output Format**: JSON object representing the created checklist

**Usage Example**: 
```bash
trello_manager.sh create-checklist ZpTWAoTn "Implementation Tasks"
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L396-L407)

### add-checklist-item
Adds a new item to an existing checklist.

**Syntax**: `trello_manager.sh add-checklist-item <checklist_id> <name>`

**Parameters**: 
- `checklist_id` (required): The ID of the checklist to add the item to
- `name` (required): The name/title of the checklist item

**Output Format**: JSON object representing the created checklist item

**Usage Example**: 
```bash
trello_manager.sh add-checklist-item abc123def456ghi789jkl "Complete documentation"
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L409-L420)

## Label Operations
Label operations enable the management of labels on Trello boards and their application to cards.

### list-labels
Retrieves all labels on a specified board.

**Syntax**: `trello_manager.sh list-labels [board_id]`

**Parameters**: 
- `board_id` (optional): The ID of the board to list labels from. Defaults to `TRELLO_DEFAULT_BOARD`

**Output Format**: JSON array of label objects

**Usage Example**: 
```bash
trello_manager.sh list-labels 5e8f9b1c4e2a2d3456789abc
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L422-L433)

### create-label
Creates a new label on a specified board with a specific color.

**Syntax**: `trello_manager.sh create-label <name> <color> [board_id]`

**Parameters**: 
- `name` (required): The name of the label
- `color` (required): The color of the label (e.g., "yellow", "red", "green", "blue", "purple", "orange", "black", "sky", "lime", "pink", "null")
- `board_id` (optional): The ID of the board to create the label on. Defaults to `TRELLO_DEFAULT_BOARD`

**Output Format**: JSON object representing the created label

**Usage Example**: 
```bash
trello_manager.sh create-label "Urgent" "red" 5e8f9b1c4e2a2d3456789abc
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L451)

### delete-label
Deletes a label from a board.

**Syntax**: `trello_manager.sh delete-label <label_id>`

**Parameters**: 
- `label_id` (required): The ID of the label to delete

**Output Format**: Empty response on success

**Usage Example**: 
```bash
trello_manager.sh delete-label lbl123abc456def
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L453-L464)

### add-label
Attaches a label to a specified card.

**Syntax**: `trello_manager.sh add-label <card_id> <label_id>`

**Parameters**: 
- `card_id` (required): The ID of the card to attach the label to
- `label_id` (required): The ID of the label to attach

**Output Format**: JSON object representing the updated card

**Usage Example**: 
```bash
trello_manager.sh add-label ZpTWAoTn lbl123abc456def
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L466-L477)

### remove-label
Removes a label from a specified card.

**Syntax**: `trello_manager.sh remove-label <card_id> <label_id>`

**Parameters**: 
- `card_id` (required): The ID of the card to remove the label from
- `label_id` (required): The ID of the label to remove

**Output Format**: JSON object representing the updated card

**Usage Example**: 
```bash
trello_manager.sh remove-label ZpTWAoTn lbl123abc456def
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L479-L490)

### list-card-labels
Retrieves all labels currently attached to a specified card.

**Syntax**: `trello_manager.sh list-card-labels <card_id>`

**Parameters**: 
- `card_id` (required): The ID of the card to list labels for

**Output Format**: JSON array of label objects

**Usage Example**: 
```bash
trello_manager.sh list-card-labels ZpTWAoTn
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L492-L503)

## Member Operations
Member operations provide functionality for retrieving information about board members.

### list-board-members
Retrieves all members of a specified board.

**Syntax**: `trello_manager.sh list-board-members [board_id]`

**Parameters**: 
- `board_id` (optional): The ID of the board to list members from. Defaults to `TRELLO_DEFAULT_BOARD`

**Output Format**: JSON array of member objects with fullName and username fields

**Usage Example**: 
```bash
trello_manager.sh list-board-members 5e8f9b1c4e2a2d3456789abc
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L505-L516)

## Command Execution and API Integration
The Trello SDK commands interact with the Trello API through a set of wrapper functions that handle authentication and HTTP requests. Each command maps to specific API endpoints with appropriate HTTP methods.

### API Request Functions
The script implements four primary functions for API communication:

- `trello_get()`: Handles GET requests for retrieving data
- `trello_post()`: Handles POST requests for creating resources
- `trello_put()`: Handles PUT requests for updating resources
- `trello_delete()`: Handles DELETE requests for removing resources

These functions automatically include the required API key and token in all requests and handle the base API URL configuration.

### Authentication Mechanism
All commands require Trello API credentials, which are loaded from environment variables or a `.env` file:

- `TRELLO_API_KEY`: The API key for authentication
- `TRELLO_TOKEN`: The authentication token with appropriate permissions
- `TRELLO_DEFAULT_BOARD`: Optional default board ID for commands that require a board context

The `require_credentials()` function validates that these credentials are set before executing any API request.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L110-L167)

## Error Handling and Exit Codes
The Trello SDK implements comprehensive error handling to provide clear feedback and ensure reliable operation.

### Validation and Error Messages
Commands perform input validation and provide descriptive error messages when parameters are missing or invalid. The script uses exit code 1 for all error conditions, with error messages directed to stderr.

### Credential Validation
The `require_credentials()` function checks for the presence of required API credentials and exits with an error message if they are not set.

### Command Validation
The main command dispatcher validates that a recognized command is provided, displaying a helpful message when an unknown command is specified.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L108-L110)

## Common Issues and Solutions
This section addresses frequently encountered issues when using the Trello SDK commands.

### Missing Credentials
**Issue**: "Error: TRELLO_API_KEY and TRELLO_TOKEN must be set"
**Solution**: Ensure credentials are set in the `.env` file or environment variables. The `.env` file should contain:
```
TRELLO_API_KEY=your_api_key_here
TRELLO_TOKEN=your_token_here
TRELLO_DEFAULT_BOARD=optional_default_board_id
```

### Invalid Card IDs
**Issue**: "Error: Unable to extract card id from input"
**Solution**: Verify that the card ID or URL is correct. The script accepts both card IDs (e.g., ZpTWAoTn) and full Trello URLs (e.g., https://trello.com/c/ZpTWAoTn).

### Board ID Requirements
**Issue**: Commands like `list-lists` fail when no board ID is provided
**Solution**: Either specify the board ID as a parameter or set the `TRELLO_DEFAULT_BOARD` environment variable.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L189-L200)
- [trello_manager.sh](file://scripts/trello_manager.sh#L176-L187)

## Performance Considerations
When using the Trello SDK commands, consider the following performance implications.

### Rate Limiting
The Trello API enforces rate limits on requests. While the exact limits are not documented in the script, frequent consecutive API calls may trigger rate limiting. Implement appropriate delays between intensive operations when scripting automated workflows.

### Network Latency
Each command makes at least one HTTP request to the Trello API. Operations that require multiple API calls (like `read` with full details) will have longer execution times due to network latency.

### Command Chaining
For scripts that perform multiple operations, consider the cumulative effect of API calls and implement error handling to manage partial failures.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L110-L167)