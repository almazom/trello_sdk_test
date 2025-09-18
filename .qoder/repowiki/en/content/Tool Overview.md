# Tool Overview

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [test_card_reading.py](file://tests/test_card_reading.py)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Architecture Overview](#architecture-overview)
3. [Command Interface](#command-interface)
4. [Configuration and Authentication](#configuration-and-authentication)
5. [Data Flow and Processing](#data-flow-and-processing)
6. [Core Functionality](#core-functionality)
7. [Error Handling](#error-handling)
8. [Testing and Validation](#testing-and-validation)

## Introduction

The Trello CLI Tool is a command-line interface designed for managing Trello boards, lists, cards, labels, and other entities through shell commands. It provides a programmatic way to interact with the Trello REST API, enabling automation and integration with other command-line tools and scripts. The tool is implemented as a procedural bash script that serves as a facade to the Trello API, using curl for HTTP requests and Python for response parsing and formatting.

This documentation provides both conceptual overviews for beginners and technical details for experienced developers. It covers the tool's architecture, command interface, configuration requirements, data flow, core functionality, error handling mechanisms, and testing framework. The documentation uses terminology consistent with the codebase such as 'card_id', 'list_id', and 'board_id' to ensure clarity and precision.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L542)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md#L1-L106)

## Architecture Overview

The Trello CLI Tool follows a procedural architecture implemented in bash, acting as a facade between the user and the Trello REST API. The architecture consists of three main components: the command dispatcher, the API communication layer, and the response processing pipeline.

The tool uses a modular design where each command is implemented as a separate function within the main script. These functions handle specific operations such as reading cards, creating cards, updating card details, and managing labels. The architecture leverages bash's built-in capabilities for string manipulation, conditional logic, and function definition to create a robust command-line interface.

The API communication layer is built around curl commands that make HTTP requests to the Trello API endpoints. The tool implements wrapper functions for different HTTP methods (GET, POST, PUT, DELETE) that automatically include the required authentication parameters. These wrapper functions ensure consistent handling of API credentials across all operations.

For response processing, the tool integrates with a Python script (trello_card_parser.py) that formats JSON responses into human-readable output. This separation of concerns allows the bash script to focus on command routing and API communication, while the Python script handles the presentation layer.

```mermaid
graph TD
User[User Command] --> CLI[trello_manager.sh]
CLI --> |Parse Command| Dispatcher[Command Dispatcher]
Dispatcher --> |Route Command| Function[Command Function]
Function --> |Make API Request| API[Trello REST API]
API --> |Return JSON Response| CLI
CLI --> |Pipe to Python| Parser[trello_card_parser.py]
Parser --> |Formatted Output| User
Config[.env File] --> |Load Credentials| CLI
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L542)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L542)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

## Command Interface

The Trello CLI Tool provides a comprehensive command interface for managing Trello entities. The interface follows a consistent pattern of `trello_manager.sh <command> [args]`, where the command determines the operation to perform and the arguments provide the necessary parameters.

The tool supports a wide range of commands for different operations:
- Board management: `list-boards`, `board-info`, `list-board-members`
- List management: `list-lists`, `create-list`, `archive-list`
- Card management: `list-cards`, `create-card`, `read`, `show`, `card-info`, `details`, `update-card`, `move-card`, `archive-card`, `reopen-card`
- Comment management: `add-comment`
- Checklist management: `create-checklist`, `add-checklist-item`
- Label management: `list-labels`, `create-label`, `delete-label`, `add-label`, `remove-label`, `list-card-labels`

The command interface includes several aliases for convenience. For example, `read`, `show`, and `--read_card` are all aliases for the same card reading functionality. Similarly, `card-info` and `details` are aliases for retrieving detailed card information.

Commands support various options and flags to modify their behavior. For example, the `read` command accepts `--basic` or `--simple` flags to return only basic card information (name and description), while omitting checklists and comments. The `details` and `card-info` commands accept `--full` or `--all` flags to include complete information including checklists and comments.

The tool provides a comprehensive help system accessible via the `help` command or `-h`/`--help` flags. The help output includes detailed usage information, command descriptions, and practical examples to help users understand how to use each command effectively.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L50-L108)
- [trello_manager.sh](file://scripts/trello_manager.sh#L507-L540)

## Configuration and Authentication

The Trello CLI Tool requires proper configuration and authentication to access the Trello API. Authentication is handled through API key and token credentials that must be set before using any commands.

The tool supports two methods for providing credentials:
1. Environment variables: `TRELLO_API_KEY` and `TRELLO_TOKEN`
2. .env file: A configuration file in the project root directory

The tool automatically loads credentials from a `.env` file if it exists in the project root directory. This file should contain the following variables:
```
TRELLO_API_KEY=your_api_key_here
TRELLO_TOKEN=your_token_here
TRELLO_DEFAULT_BOARD=your_default_board_id_here
```

The `TRELLO_DEFAULT_BOARD` environment variable is optional but recommended as it allows commands to operate on a default board without requiring the board ID as a parameter. This is particularly useful for commands like `list-lists`, `board-info`, and `list-labels` that require a board context.

The tool implements a `require_credentials` function that checks for the presence of both `TRELLO_API_KEY` and `TRELLO_TOKEN` before making any API requests. If either credential is missing, the tool displays an error message and exits with a non-zero status code. This ensures that users are aware of missing configuration before attempting API operations.

All API requests include the credentials as URL-encoded parameters in the request body, following the Trello API authentication requirements. The credentials are automatically included by the wrapper functions (`trello_get`, `trello_post`, `trello_put`, `trello_delete`) that handle the HTTP requests.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L7-L15)
- [trello_manager.sh](file://scripts/trello_manager.sh#L109-L110)

## Data Flow and Processing

The data flow in the Trello CLI Tool follows a consistent pattern from user command to API request to formatted output. This section illustrates the processing pipeline for the `read` command, which serves as a representative example of the tool's data flow.

When a user executes a command like `trello_manager.sh read ZpTWAoTn`, the following sequence occurs:

1. The command is parsed and routed to the appropriate function (`command_read`)
2. The card identifier is extracted (supporting both card IDs and full URLs)
3. An HTTP GET request is made to the Trello API endpoint `/cards/{card_id}`
4. The JSON response is processed and formatted for display
5. The formatted output is returned to the user

For the `read` command with basic output (`--basic` flag), the JSON response is piped to the `trello_card_parser.py` script, which transforms the structured data into a human-readable format. The parser extracts the card name, description, and URL, then formats them with a header line of dashes under the name and a "Link:" prefix for the URL.

For commands that return detailed information (like `details --full`), the tool makes multiple API requests to retrieve related data such as checklists and comments. The output is organized into sections with clear headers ("=== CARD DETAILS ===", "=== CHECKLISTS ===", "=== COMMENTS AND ACTIONS ===") and each section's JSON is pretty-printed using Python's json.tool module.

```mermaid
sequenceDiagram
participant User as "User"
participant CLI as "trello_manager.sh"
participant API as "Trello API"
participant Parser as "trello_card_parser.py"
User->>CLI : read ZpTWAoTn
CLI->>CLI : Parse command and extract card_id
CLI->>API : GET /cards/ZpTWAoTn
API-->>CLI : JSON response
CLI->>Parser : Pipe JSON to parser
Parser->>Parser : Extract name, desc, shortUrl
Parser->>Parser : Format output
Parser-->>CLI : Formatted text
CLI-->>User : Display formatted output
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

## Core Functionality

The Trello CLI Tool provides comprehensive functionality for managing Trello entities through command-line operations. This section details the key operations supported by the tool.

### Card Management
The tool supports full CRUD operations for cards:
- **Reading cards**: The `read` command retrieves card information and displays it in a formatted manner. It supports both basic output (name and description) and full output (including checklists and comments).
- **Creating cards**: The `create-card` command creates a new card in a specified list with a given name and optional description.
- **Updating cards**: The `update-card` command modifies a card's name and/or description using `--name` and `--desc` flags.
- **Moving cards**: The `move-card` command changes a card's list by updating its `idList` property.
- **Archiving cards**: The `archive-card` command closes a card by setting its `closed` property to true.
- **Reopening cards**: The `reopen-card` command reopens a previously archived card.

### List and Board Management
The tool provides operations for managing lists and boards:
- **Listing boards**: The `list-boards` command retrieves all boards accessible to the authenticated user.
- **Board information**: The `board-info` command returns metadata about a specific board.
- **Listing lists**: The `list-lists` command retrieves all open lists on a board.
- **Creating lists**: The `create-list` command creates a new list on a specified board.
- **Archiving lists**: The `archive-list` command closes a list.

### Label and Checklist Management
The tool supports operations for managing labels and checklists:
- **Label operations**: Users can list, create, delete, add, and remove labels from cards and boards.
- **Checklist operations**: Users can create checklists on cards and add items to existing checklists.

### Comment Management
The tool allows users to add comments to cards using the `add-comment` command, which creates a new comment action on the specified card.

Each command implements proper parameter validation and provides clear usage instructions when incorrect arguments are provided. The tool follows a consistent pattern of command implementation, making it easy to understand and use the various operations.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L508)

## Error Handling

The Trello CLI Tool implements comprehensive error handling to provide clear feedback when operations fail. The error handling strategy includes input validation, API error handling, and response parsing error handling.

Input validation occurs at the beginning of each command function, checking for required parameters and displaying helpful usage messages when parameters are missing or invalid. For example, the `create-card` command validates that both `list_id` and `name` are provided, while the `update-card` command ensures that at least one of `--name` or `--desc` is specified.

API error handling is implemented through the `require_credentials` function, which checks for the presence of API credentials before making any requests. If credentials are missing, the tool displays a clear error message indicating that `TRELLO_API_KEY` and `TRELLO_TOKEN` must be set, typically via the `.env` file.

Response parsing error handling is primarily handled by the `trello_card_parser.py` script. This script validates that the input is valid JSON and checks for Trello API error responses that include a "message" field. When an API error is detected, the parser extracts and displays the error message and details in a user-friendly format.

The tool also handles card ID extraction errors. When a user provides an invalid card identifier (neither a valid ID nor a Trello card URL), the tool displays an error message indicating that it cannot extract the card ID from the input.

All error messages are directed to stderr, while normal output is sent to stdout, allowing users to separate error information from successful command output when scripting or redirecting output.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L109-L110)
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

## Testing and Validation

The Trello CLI Tool is supported by a comprehensive test suite that validates its functionality and ensures reliability. The test suite is implemented in Python using the pytest framework and includes tests for both basic and detailed card reading operations.

The test suite verifies several key aspects of the tool's behavior:
- Basic card reading functionality, including proper formatting with the name followed by a line of dashes and the URL prefixed with "Link:"
- Support for both card IDs and full Trello URLs as input
- Error handling for invalid card IDs
- JSON output format for detailed card information
- Full details output with proper section headers and JSON formatting
- Inclusion of labels, attachments, checklists, and comments in full details output
- Proper output formatting and readability

The tests use subprocess calls to execute the actual `trello_manager.sh` script, ensuring that the integration between the bash script and the Python parser works correctly. This approach tests the complete execution path rather than individual components in isolation.

The test suite has verified that all 8 test cases pass successfully, covering the core functionality of the tool. The TEST_SUMMARY.md file provides a detailed report of the test coverage, including specific scenarios tested and the expected output format for different commands.

The automated tests complement manual testing recommendations, which suggest verifying the tool's behavior with various card types (cards with no description, multiple checklists, many comments, various attachments, and multiple labels) and edge cases (very long descriptions, special characters in names).

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L1-L277)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md#L1-L106)