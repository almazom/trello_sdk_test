# Card Commands

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh)
- [test_card_reading.py](file://tests/test_card_reading.py)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Card Management Commands](#card-management-commands)
3. [Card ID Extraction](#card-id-extraction)
4. [Output Formatting and Response Processing](#output-formatting-and-response-processing)
5. [Command Implementation Details](#command-implementation-details)
6. [Error Handling and Troubleshooting](#error-handling-and-troubleshooting)
7. [Performance Considerations](#performance-considerations)
8. [Testing and Validation](#testing-and-validation)

## Introduction
This document provides comprehensive documentation for card management commands in the Trello SDK CLI. The commands enable users to create, read, update, move, archive, reopen, and comment on Trello cards through a command-line interface. The implementation leverages the Trello API to interact with card resources, with careful attention to parameter handling, response processing, and user experience. The commands support both direct card IDs and full Trello URLs as input, with automatic ID extraction. Output formatting varies by command, ranging from human-readable formats to structured JSON, depending on the use case and requested detail level.

## Card Management Commands
The Trello SDK CLI provides a comprehensive set of commands for managing cards, each corresponding to specific Trello API endpoints and operations. These commands follow a consistent pattern of authentication, parameter validation, API interaction, and response handling.

### Create Card
The `create-card` command creates a new card in a specified list by sending a POST request to the `/cards` endpoint. It requires a list ID and card name as mandatory parameters, with an optional description. The command constructs the request with the `idList`, `name`, and `desc` parameters encoded in the request body.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant API as Trello API
User->>CLI : create-card <list_id> <name> [desc]
CLI->>CLI : Validate parameters
CLI->>API : POST /cards
API-->>CLI : Return card object
CLI-->>User : Display created card
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L180)

### Read/Show Card
The `read` and `show` commands (aliases for `--read_card`) retrieve card information with different output formats. By default, they provide full card details including checklists and comments. When used with `--basic` or `--simple` flags, they return only basic information (name and description). The command processes the response through `trello_card_parser.py` for human-readable formatting.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant Parser as trello_card_parser.py
participant API as Trello API
User->>CLI : read <card_id>
CLI->>CLI : Extract card ID
CLI->>API : GET /cards/{card_id}
API-->>CLI : Return card data
CLI->>Parser : Pipe response
Parser-->>User : Formatted output
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L333-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

### Update Card
The `update-card` command modifies existing card properties by sending a PUT request to the `/cards/{card_id}` endpoint. It supports updating the card name and description through `--name` and `--desc` parameters. The command validates that at least one update parameter is provided and constructs a dynamic payload based on the specified changes.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant API as Trello API
User->>CLI : update-card <card_id> --name "New Name"
CLI->>CLI : Parse arguments
CLI->>CLI : Validate parameters
CLI->>API : PUT /cards/{card_id}
API-->>CLI : Return updated card
CLI-->>User : Display result
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L270-L331)

### Move Card
The `move-card` command relocates a card from one list to another by updating its `idList` property via a PUT request to the `/cards/{card_id}` endpoint. This operation changes the card's position within the board structure without altering its content.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant API as Trello API
User->>CLI : move-card <card_id> <list_id>
CLI->>CLI : Extract card ID
CLI->>API : PUT /cards/{card_id}
API-->>CLI : Return moved card
CLI-->>User : Confirm move
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L215-L225)

### Archive and Reopen Card
The `archive-card` and `reopen-card` commands control a card's active status by modifying its `closed` property. Archiving sets `closed=true` while reopening sets `closed=false`, both using PUT requests to the `/cards/{card_id}` endpoint. These operations effectively hide or reveal cards within Trello's interface.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant API as Trello API
User->>CLI : archive-card <card_id>
CLI->>CLI : Extract card ID
CLI->>API : PUT /cards/{card_id}?closed=true
API-->>CLI : Return archived card
CLI-->>User : Confirm archive
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L227-L251)

### Add Comment
The `add-comment` command appends a comment to a card by sending a POST request to the `/cards/{card_id}/actions/comments` endpoint. The comment text is included in the request body as the `text` parameter. This creates a new action on the card that appears in the card's activity feed.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant API as Trello API
User->>CLI : add-comment <card_id> "Comment text"
CLI->>CLI : Extract card ID
CLI->>API : POST /cards/{card_id}/actions/comments
API-->>CLI : Return comment action
CLI-->>User : Confirm comment added
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L215-L225)

## Card ID Extraction
The `extract_card_id` function enables flexible input by accepting both direct card IDs and full Trello card URLs. When provided with a URL, it uses a regular expression to extract the 8-character alphanumeric card ID from the URL path. This function is critical for user convenience, allowing commands to work with copied URLs without requiring manual ID extraction.

```bash
# Examples of valid inputs
trello_manager.sh read ZpTWAoTn
trello_manager.sh read https://trello.com/c/ZpTWAoTn/card-name
trello_manager.sh show https://trello.com/c/ZpTWAoTn
```

The function handles edge cases such as empty input (returning empty string) and invalid formats (returning the original input). This approach ensures that valid card IDs pass through unchanged while URLs are properly parsed.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L27-L42)

## Output Formatting and Response Processing
The CLI employs different output strategies based on the command and requested detail level. The `read` and `show` commands use a human-readable format processed by `trello_card_parser.py`, while `card-info` and `details` commands return structured JSON.

### Human-Readable Format
The `trello_card_parser.py` script transforms JSON responses into a clean, readable format with the card name followed by a line of dashes, the description (or "[No description]" placeholder), and a link to the card. This formatting enhances usability for quick reference and reporting.

```python
# Output format example
Card Name
----------
Card description here

Link: https://trello.com/c/ZpTWAoTn
```

The parser handles JSON parsing errors and Trello API error responses, providing meaningful error messages to users.

### Structured JSON Output
The `card-info` and `details` commands return raw JSON output, which is useful for scripting and integration with other tools. When called with `--full` or `--all` flags, these commands make additional API requests to retrieve checklists and comments, organizing them into distinct sections with clear headers.

```mermaid
flowchart TD
Start([Command Execution]) --> CheckFull["Check for --full flag"]
CheckFull --> |No| BasicInfo["Get basic card info"]
CheckFull --> |Yes| FullInfo["Get complete card info"]
FullInfo --> CardDetails["Get card details"]
FullInfo --> Checklists["Get checklists"]
FullInfo --> Comments["Get comments/actions"]
BasicInfo --> Output["Return JSON"]
CardDetails --> Output
Checklists --> Output
Comments --> Output
Output --> End([Formatted Output])
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L398-L438)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L333-L438)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

## Command Implementation Details
The card management commands share a common implementation pattern that includes parameter validation, credential checking, API interaction, and error handling. Each command follows the principle of least privilege, requesting only the necessary data and permissions.

### Data Flow for Read Operations
Read operations that include checklists and comments follow a multi-step process to gather comprehensive card information. The `command_read` function first retrieves the main card details, then makes separate requests for checklists and actions (comments). This approach ensures complete data retrieval while maintaining clear separation of concerns.

```mermaid
sequenceDiagram
participant User
participant CLI as trello_manager.sh
participant API as Trello API
User->>CLI : read --full <card_id>
CLI->>API : GET /cards/{card_id}
API-->>CLI : Card details
CLI->>API : GET /cards/{card_id}/checklists
API-->>CLI : Checklists
CLI->>API : GET /cards/{card_id}/actions
API-->>CLI : Actions
CLI-->>User : Formatted output with sections
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L333-L438)

### Parameter Requirements and Validation
All commands implement strict parameter validation to prevent API errors and ensure meaningful user feedback. Required parameters are checked at the beginning of each command function, with clear usage messages displayed when validation fails. Optional parameters are handled with default values or conditional processing.

For example, the `update-card` command requires at least one of `--name` or `--desc` to be specified, preventing empty update requests. The `move-card` command validates both card and list IDs before making the API call.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L438)

## Error Handling and Troubleshooting
The CLI implements comprehensive error handling for common issues such as malformed card IDs, authentication failures, and API errors. Each command validates input parameters and credentials before making API requests, providing specific error messages to guide users toward resolution.

### Common Issues and Solutions
**Malformed Card IDs**: When a card ID cannot be extracted from input, the command returns a clear error message indicating the problem. Users should verify that they are providing a valid card ID or URL.

**Authentication Failures**: If `TRELLO_API_KEY` or `TRELLO_TOKEN` are not set, commands display an error message directing users to check their `.env` file. This prevents repeated failed API requests due to missing credentials.

**Comment Formatting**: Comments are sent as plain text to the Trello API. Special characters and formatting should be tested to ensure they display correctly in the Trello interface.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L50-L60)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L37)

## Performance Considerations
The implementation considers performance implications of frequent operations, particularly around card updates and comment additions. Since each command makes individual API requests, batch operations should be scripted carefully to avoid rate limiting.

Frequent card updates should be consolidated when possible, as each `update-card` command generates a separate API request and corresponding activity entry in Trello. Similarly, adding multiple comments should be done with awareness that each `add-comment` command creates a distinct API call.

For applications requiring high-frequency updates, consider implementing client-side batching or caching mechanisms to reduce API call volume. The current implementation prioritizes simplicity and reliability over performance optimization, making it suitable for interactive use rather than high-throughput automation.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L438)

## Testing and Validation
The card management functionality has been thoroughly tested with both automated and manual test cases. The test suite verifies command behavior, output formatting, error handling, and edge cases.

Automated tests confirm that:
- Card ID extraction works with both IDs and URLs
- Output formatting follows the specified pattern
- Required parameters are properly validated
- API responses are correctly processed
- Error conditions are handled gracefully

Manual testing is recommended for user experience validation, particularly with cards containing various combinations of checklists, comments, attachments, and labels. Edge cases such as very long descriptions and special characters in names should also be tested manually.

```mermaid
graph TD
TestSuite[Automated Test Suite]
TestSuite --> TestIDExtraction[Card ID Extraction]
TestSuite --> TestOutputFormat[Output Formatting]
TestSuite --> TestParameterValidation[Parameter Validation]
TestSuite --> TestAPIIntegration[API Integration]
TestSuite --> TestErrorHandling[Error Handling]
ManualTesting[Manual Testing Recommendations]
ManualTesting --> UserExperience[User Experience]
ManualTesting --> CardTypes[Various Card Types]
ManualTesting --> EdgeCases[Edge Cases]
```

**Diagram sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L1-L37)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L37)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md#L1-L105)

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L1-L37)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L37)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md#L1-L105)