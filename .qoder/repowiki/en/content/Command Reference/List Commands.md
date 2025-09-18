# List Commands

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [List Management Commands Overview](#list-management-commands-overview)
3. [Command Implementation and Data Flow](#command-implementation-and-data-flow)
4. [Board Context and Default Resolution](#board-context-and-default-resolution)
5. [Error Handling and Common Issues](#error-handling-and-common-issues)
6. [Best Practices for List Lifecycle Management](#best-practices-for-list-lifecycle-management)
7. [Performance Considerations](#performance-considerations)
8. [Conclusion](#conclusion)

## Introduction

This document provides comprehensive documentation for list management commands in the Trello SDK CLI. It details the implementation and usage of `list-lists`, `create-list`, and `archive-list` commands, which enable users to programmatically manage Trello lists through a command-line interface. The commands interact with the Trello API to retrieve, create, and archive lists within boards, providing a powerful automation tool for workflow management. The implementation follows a consistent pattern of parameter validation, API interaction, and error handling, ensuring reliable operation within automated scripts and interactive sessions.

## List Management Commands Overview

The Trello SDK CLI provides three primary commands for managing lists: `list-lists`, `create-list`, and `archive-list`. These commands enable complete lifecycle management of Trello lists, from creation to archival. The `list-lists` command retrieves all open lists on a specified board, returning their names and IDs. The `create-list` command creates a new list on a board with a specified name, while `archive-list` permanently archives a list by setting its closed status to true. All commands follow consistent parameter patterns and error reporting standards, making them predictable and easy to use in automation scripts.

### Command Syntax and Parameters

The list management commands follow standardized invocation patterns with clear parameter requirements:

- **list-lists [board_id]**: Retrieves open lists from a board. The board_id parameter is optional and defaults to the value of TRELLO_DEFAULT_BOARD environment variable.
- **create-list <name> [board_id]**: Creates a new list with the specified name. The board_id parameter is optional and defaults to TRELLO_DEFAULT_BOARD.
- **archive-list <list_id>**: Archives the specified list. The list_id parameter is required and must be a valid Trello list identifier.

Each command validates its required parameters and provides descriptive usage messages when incorrect arguments are provided, ensuring users can quickly correct invocation errors.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L164-L167)
- [trello_manager.sh](file://scripts/trello_manager.sh#L200-L205)
- [trello_manager.sh](file://scripts/trello_manager.sh#L211-L213)

## Command Implementation and Data Flow

The implementation of list management commands follows a consistent pattern of parameter validation, API interaction, and response handling. Each command first validates its required parameters, ensuring all necessary inputs are present before proceeding. After validation, the commands invoke specialized HTTP wrapper functions (`trello_get`, `trello_post`, `trello_put`) that handle authentication and API communication. The data flow begins with command invocation, proceeds through parameter processing, executes the appropriate API request, and returns the response to the user.

### API Endpoint Interactions

The list management commands interact with specific Trello API endpoints using different HTTP methods:

```mermaid
flowchart TD
A[Command Execution] --> B{Command Type}
B --> |list-lists| C[GET /boards/{board_id}/lists]
B --> |create-list| D[POST /lists]
B --> |archive-list| E[PUT /lists/{list_id}]
C --> F[Return List Array]
D --> G[Return Created List]
E --> H[Return Updated List Status]
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L164)
- [trello_manager.sh](file://scripts/trello_manager.sh#L200)
- [trello_manager.sh](file://scripts/trello_manager.sh#L211)

The `list-lists` command uses a GET request to `/boards/{board_id}/lists` to retrieve all open lists on the specified board. The `create-list` command uses a POST request to `/lists` with the list name and board ID in the request body to create a new list. The `archive-list` command uses a PUT request to `/lists/{list_id}` with `closed=true` in the request body to archive the specified list. All API requests include the necessary authentication credentials (API key and token) automatically.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L164-L213)
- [trello_manager.sh](file://scripts/trello_manager.sh#L100-L120)

## Board Context and Default Resolution

List operations in the Trello SDK CLI are inherently tied to board context, as lists cannot exist independently of boards. The implementation handles board context through both explicit parameters and default resolution. When a board_id is not explicitly provided, the commands automatically resolve to the default board specified in the TRELLO_DEFAULT_BOARD environment variable. This default resolution mechanism enables simpler command invocation for users who primarily work with a single board, while still supporting explicit board specification for multi-board workflows.

### Default Board Resolution Flow

The default board resolution process follows a clear decision tree:

```mermaid
flowchart TD
Start([Command Execution]) --> ValidateInput["Validate Required Parameters"]
ValidateInput --> CheckBoardID{"Board ID Provided?"}
CheckBoardID --> |Yes| UseProvided["Use Provided Board ID"]
CheckBoardID --> |No| CheckDefault{"TRELLO_DEFAULT_BOARD Set?"}
CheckDefault --> |Yes| UseDefault["Use Default Board ID"]
CheckDefault --> |No| ReturnError["Return Usage Error"]
UseProvided --> ExecuteCommand
UseDefault --> ExecuteCommand
ReturnError --> Exit
ExecuteCommand --> Complete([Command Complete])
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L164-L167)
- [trello_manager.sh](file://scripts/trello_manager.sh#L200-L205)

This flow ensures that commands only proceed when a valid board context is established, either through explicit parameter or default configuration. The environment variable approach allows users to configure their preferred board once in the .env file, reducing the need to specify the board ID repeatedly in commands.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L0-L32)
- [trello_manager.sh](file://scripts/trello_manager.sh#L164-L167)

## Error Handling and Common Issues

The list management commands implement comprehensive error handling to address common issues that may arise during operation. Each command validates its required parameters and provides clear error messages when validation fails. Common issues include attempting to archive non-existent lists, creating lists on invalid boards, or missing required authentication credentials. The commands handle these scenarios gracefully by providing descriptive error messages that guide users toward resolution.

### Common Error Scenarios and Solutions

| Error Scenario | Cause | Solution |
|----------------|------|----------|
| Missing list_id parameter | Required parameter not provided to archive-list | Provide a valid list ID as the first argument |
| Invalid board_id | Specified board does not exist or is inaccessible | Verify board ID and user permissions on the board |
| Authentication failure | Missing TRELLO_API_KEY or TRELLO_TOKEN | Ensure credentials are set in .env file or environment |
| List already archived | Attempting to archive an already archived list | Check list status before archiving or handle idempotently |

The implementation uses consistent error reporting through stderr with descriptive messages, making it easy to identify and resolve issues in both interactive and automated contexts.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L211-L213)
- [trello_manager.sh](file://scripts/trello_manager.sh#L200-L205)
- [trello_manager.sh](file://scripts/trello_manager.sh#L164-L167)

## Best Practices for List Lifecycle Management

Effective list lifecycle management with the Trello SDK CLI involves following several best practices to ensure reliable and maintainable automation. First, always set the TRELLO_DEFAULT_BOARD environment variable to reduce command verbosity when working primarily with a single board. Second, implement proper error checking in scripts by validating command exit codes before proceeding to subsequent operations. Third, consider the impact of archiving lists, as this action is permanent and cannot be undone through the API.

### Recommended Workflow Patterns

When managing lists programmatically, follow these recommended patterns:

1. **Idempotent Operations**: Design scripts to handle cases where a list might already exist or be archived, making operations idempotent.
2. **Validation Before Action**: Use `list-lists` to verify list existence before attempting to archive or modify.
3. **Error Recovery**: Implement retry logic with exponential backoff for transient API failures.
4. **Audit Logging**: Capture command outputs and responses for audit and debugging purposes.
5. **Batch Operations**: When creating multiple lists, consider the API rate limits and implement appropriate delays.

These practices ensure robust and reliable list management automation that can handle edge cases and recover from transient failures.

**Section sources**
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L84-L130)

## Performance Considerations

While the list management commands are generally efficient, certain usage patterns can impact performance, especially when executed at scale. Frequent list creation and archival operations generate API calls that count against rate limits and create activity history on boards. When managing large numbers of lists, consider batching operations and implementing appropriate delays between requests to avoid hitting rate limits. The current implementation makes synchronous API calls, so each command waits for the API response before completing.

For high-frequency operations, consider the following performance optimizations:
- Cache board and list information locally to reduce redundant API calls
- Implement connection reuse where possible
- Batch related operations to minimize round trips
- Monitor API rate limit headers and adjust request frequency accordingly

The simplicity of the current implementation prioritizes reliability and ease of use over maximum performance, making it suitable for most automation scenarios.

## Conclusion

The list management commands in the Trello SDK CLI provide a robust and user-friendly interface for programmatically managing Trello lists. Through consistent implementation patterns, clear error handling, and support for default board resolution, these commands enable efficient automation of board organization workflows. By understanding the command syntax, data flow, and best practices outlined in this document, users can effectively leverage these tools to manage their Trello boards programmatically. The combination of parameter validation, API interaction, and error reporting creates a reliable foundation for both interactive use and integration into larger automation scripts.