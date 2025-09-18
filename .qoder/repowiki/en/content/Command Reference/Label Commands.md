# Label Commands

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Label Management Commands](#label-management-commands)
3. [Command Implementation and Data Flow](#command-implementation-and-data-flow)
4. [Trello Data Model Relationships](#trello-data-model-relationships)
5. [Common Issues and Troubleshooting](#common-issues-and-troubleshooting)
6. [Best Practices for Label Usage](#best-practices-for-label-usage)
7. [Conclusion](#conclusion)

## Introduction
This document provides comprehensive documentation for label management commands in the Trello SDK CLI. It details the implementation, usage, and integration of label-related operations including creation, deletion, assignment, and listing of labels on boards and cards. The commands interact directly with Trello's REST API to manage categorization metadata that enhances card organization and workflow visibility.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L52-L59)

## Label Management Commands
The Trello CLI provides a complete set of commands for managing labels across boards and cards. These commands enable users to organize tasks through visual categorization using color-coded labels.

### list-labels
Retrieves all labels defined on a specific board. If no board ID is provided, it uses the default board specified in environment variables.

**Syntax**: `trello_manager.sh list-labels [board_id]`  
**API Endpoint**: `GET /boards/{board_id}/labels`  
**Output**: JSON array of label objects containing id, name, color, and board association

### create-label
Creates a new label on a board with specified name and color.

**Syntax**: `trello_manager.sh create-label <name> <color> [board_id]`  
**API Endpoint**: `POST /labels`  
**Parameters**: name (string), color (Trello-supported color name), board_id (optional)  
**Output**: Created label object with unique ID

### delete-label
Removes a label from the board by its ID. This operation cannot be undone.

**Syntax**: `trello_manager.sh delete-label <label_id>`  
**API Endpoint**: `DELETE /labels/{label_id}`  
**Output**: HTTP 200 on success, error response on failure

### add-label
Attaches an existing label to a card by associating the label ID with the card.

**Syntax**: `trello_manager.sh add-label <card_id> <label_id>`  
**API Endpoint**: `POST /cards/{card_id}/idLabels`  
**Output**: Updated card object with new label association

### remove-label
Detaches a label from a card by removing the label ID association.

**Syntax**: `trello_manager.sh remove-label <card_id> <label_id>`  
**API Endpoint**: `DELETE /cards/{card_id}/idLabels/{label_id}`  
**Output**: HTTP 200 on success, error response on failure

### list-card-labels
Lists all labels currently applied to a specific card.

**Syntax**: `trello_manager.sh list-card-labels <card_id>`  
**API Endpoint**: `GET /cards/{card_id}/labels`  
**Output**: JSON array of label objects currently assigned to the card

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L483)

## Command Implementation and Data Flow
The label management commands follow a consistent pattern of authentication, parameter validation, and API interaction using curl-based HTTP requests. All commands require valid TRELLO_API_KEY and TRELLO_TOKEN credentials.

```mermaid
sequenceDiagram
participant CLI as "CLI Command"
participant Auth as "Authentication"
participant API as "Trello API"
CLI->>Auth : Validate credentials
Auth-->>CLI : Credentials valid
CLI->>API : HTTP Request with parameters
API-->>CLI : JSON Response
CLI->>User : Display formatted output
Note over CLI,API : All label operations follow this flow
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L483)

The data flow begins with command invocation, proceeds through parameter extraction and validation, executes the appropriate HTTP method (GET, POST, DELETE), and returns structured JSON data. The implementation uses helper functions `trello_get`, `trello_post`, and `trello_delete` to standardize API interactions.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L483)

## Trello Data Model Relationships
Labels in Trello exist within a hierarchical relationship between boards and cards. A board contains multiple labels, and each card can have multiple labels assigned.

```mermaid
erDiagram
BOARD {
string id PK
string name
string desc
}
LABEL {
string id PK
string name
string color
string idBoard FK
}
CARD {
string id PK
string name
string idBoard FK
string idList FK
}
BOARD ||--o{ LABEL : "contains"
BOARD ||--o{ CARD : "contains"
CARD }o--o{ LABEL : "has"
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L483)

Labels are board-scoped entities that can be applied to any card within that board. Each label has a unique ID, name, color property, and belongs to exactly one board. Cards reference labels through their ID, allowing multiple cards to share the same label for consistent categorization.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L483)

## Common Issues and Troubleshooting
Several common issues may arise when managing labels through the CLI, along with specific troubleshooting guidance.

### Color Validation Errors
Trello supports a predefined set of colors for labels. Using an unsupported color value will result in a 400 Bad Request error.

**Valid Colors**: yellow, purple, blue, red, green, orange, black, sky, lime, pink, gray  
**Solution**: Verify color values against the supported list before creating labels

### Permission Errors When Deleting Labels
Deleting labels requires board admin permissions. Users with only member or observer roles cannot delete labels.

**Error Pattern**: "403 Forbidden" response when calling delete-label  
**Solution**: Confirm user has admin rights on the target board or contact board administrator

### Maintaining Label Consistency Across Cards
When a label is deleted from a board, it is automatically removed from all cards that had it assigned. However, attempting to add a non-existent label ID to a card results in a 404 Not Found error.

**Best Practice**: Always verify label existence using list-labels before attempting to add-label operations

**Section sources**
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L214-L252)

## Best Practices for Label Usage
Effective label management enhances project organization and team collaboration. Follow these best practices for optimal results:

- **Standardize Naming Conventions**: Use consistent naming patterns (e.g., uppercase, PascalCase) for all labels
- **Limit Color Palette**: Restrict to 6-8 colors to maintain visual clarity and avoid confusion
- **Document Label Meanings**: Maintain a reference guide explaining what each label represents
- **Regular Cleanup**: Periodically review and archive unused labels to prevent clutter
- **Use Descriptive Names**: Choose clear, unambiguous names that convey purpose (e.g., "Urgent", "Blocked")
- **Board-Specific Labels**: Create labels scoped to individual boards rather than trying to maintain global consistency

## Conclusion
The label management commands in the Trello SDK CLI provide powerful tools for organizing and categorizing work items. By understanding the command syntax, data model relationships, and potential pitfalls, users can effectively leverage labels to enhance workflow visibility and team productivity. The implementation follows RESTful principles with clear separation of concerns and robust error handling, making it suitable for both interactive use and automation scenarios.