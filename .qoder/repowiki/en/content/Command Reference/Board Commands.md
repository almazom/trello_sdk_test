# Board Commands

<cite>
**Referenced Files in This Document**  
- [trello_manager.sh](file://scripts/trello_manager.sh)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Command Implementation and Usage](#command-implementation-and-usage)
3. [Data Flow and API Integration](#data-flow-and-api-integration)
4. [Environment Variables and Configuration](#environment-variables-and-configuration)
5. [Error Handling and Troubleshooting](#error-handling-and-troubleshooting)
6. [Performance Considerations](#performance-considerations)

## Introduction

This document provides comprehensive documentation for the board-related commands in the Trello SDK CLI, specifically focusing on `list-boards` and `board-info`. These commands enable users to retrieve information about Trello boards through a command-line interface that interacts with the Trello REST API. The implementation leverages environment variables for configuration and authentication, and follows a modular design pattern with dedicated functions for API communication and command execution.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L0-L541)

## Command Implementation and Usage

### list-boards Command

The `list-boards` command retrieves all accessible boards for the authenticated user by making a GET request to the Trello API endpoint `/members/me/boards`. This command returns board metadata including name and URL, filtering only open boards.

**Invocation Syntax**
```bash
trello_manager.sh list-boards
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L143)

### board-info Command

The `board-info` command retrieves detailed information about a specific board using its board ID. The command supports both explicit board ID parameters and default board ID resolution through environment variables.

**Invocation Syntax**
```bash
trello_manager.sh board-info <board_id>
```

**Parameters**
- `board_id` (optional): The ID of the board to retrieve information about. If not provided, the command uses the value from `TRELLO_DEFAULT_BOARD` environment variable.

The command retrieves the following fields from the Trello API:
- id
- name
- desc (description)
- url
- dateLastActivity

When no board ID is specified and `TRELLO_DEFAULT_BOARD` is not set, the command displays usage instructions and exits with an error code.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L145-L155)

## Data Flow and API Integration

### API Request Flow

The data flow for board commands follows a consistent pattern from command invocation to API response:

1. Command execution begins with parameter validation
2. Environment variables are checked for required credentials and configuration
3. The `trello_get` function constructs and executes the HTTP request
4. API response is returned to the caller

```mermaid
flowchart TD
A[Command Execution] --> B{Parameter Validation}
B --> |Valid| C[Check Environment Variables]
C --> D[Construct API Request]
D --> E[Execute trello_get Function]
E --> F[Send HTTP Request to Trello API]
F --> G[Receive JSON Response]
G --> H[Output Response to stdout]
B --> |Invalid| I[Display Usage Error]
I --> J[Exit with Error Code]
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L155)

### trello_get Function

The `trello_get` function serves as the primary interface for GET requests to the Trello API. It handles authentication by including the API key and token in the request parameters.

```mermaid
sequenceDiagram
participant User as "User/Script"
participant Command as "board-info/list-boards"
participant TrelloGet as "trello_get function"
participant API as "Trello API"
User->>Command : Execute command with parameters
Command->>TrelloGet : Call with endpoint and parameters
TrelloGet->>TrelloGet : require_credentials()
TrelloGet->>API : GET request with key/token
API-->>TrelloGet : JSON response
TrelloGet-->>Command : Return response
Command-->>User : Output formatted result
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L108-L110)

## Environment Variables and Configuration

### Required Environment Variables

The board commands depend on three key environment variables that can be set in a `.env` file or system environment:

- `TRELLO_API_KEY`: Authentication key for Trello API access
- `TRELLO_TOKEN`: Authentication token for Trello API access  
- `TRELLO_DEFAULT_BOARD`: Default board ID used when no board ID is specified

These variables are loaded from the `.env` file in the project root directory during script initialization.

### Configuration Flow

```mermaid
flowchart LR
A[Script Execution] --> B[Load .env File]
B --> C{File Exists?}
C --> |Yes| D[Source Environment Variables]
C --> |No| E[Use Empty Values]
D --> F[Set API_KEY, API_TOKEN, DEFAULT_BOARD_ID]
E --> F
F --> G[Command Execution]
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L10-L15)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L0-L32)

## Error Handling and Troubleshooting

### Common Issues and Solutions

#### Missing Credentials
When `TRELLO_API_KEY` or `TRELLO_TOKEN` are not set, the `require_credentials` function prevents command execution and displays an error message.

**Solution**: Ensure credentials are properly set in the `.env` file:
```bash
TRELLO_API_KEY=your_api_key_here
TRELLO_TOKEN=your_token_here
```

#### Invalid Board ID
When an invalid board ID is provided to `board-info`, the Trello API returns an error response. The CLI passes this response through to the user.

**Solution**: Verify the board ID is correct and that the authenticated user has access to the board.

#### Missing Default Board Configuration
When `board-info` is called without a board ID and `TRELLO_DEFAULT_BOARD` is not set, the command displays usage instructions.

**Solution**: Set the default board in `.env`:
```bash
TRELLO_DEFAULT_BOARD=your_default_board_id
```

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L150-L152)
- [trello_manager.sh](file://scripts/trello_manager.sh#L93-L96)

## Performance Considerations

### API Rate Limiting

The Trello API enforces rate limits on requests. When listing boards with `list-boards`, users should be aware of the following:

- The command retrieves only open boards (`filter=open`)
- Limited fields are requested (`fields=name,url`) to minimize response size
- No pagination is implemented, so very large numbers of boards may impact performance

For applications that frequently list boards, consider caching the results or implementing rate limit awareness in the calling application.

### Optimization Recommendations

1. **Cache board listings**: Store the results of `list-boards` for a short duration to avoid repeated API calls
2. **Use default board ID**: Configure `TRELLO_DEFAULT_BOARD` to avoid specifying board IDs repeatedly
3. **Batch operations**: When working with multiple boards, consider the overall request volume to stay within API rate limits

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L143)