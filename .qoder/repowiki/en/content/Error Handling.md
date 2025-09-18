# Error Handling

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [test_card_reading.py](file://tests/test_card_reading.py)
</cite>

## Table of Contents
1. [Common Error Messages](#common-error-messages)
2. [Error Handling Implementation](#error-handling-implementation)
3. [Exit Code Conventions](#exit-code-conventions)
4. [Troubleshooting Guide](#troubleshooting-guide)
5. [Test Suite Examples](#test-suite-examples)
6. [User Output Modes](#user-output-modes)
7. [Trello API Error Response Processing](#trello-api-error-response-processing)

## Common Error Messages

The Trello CLI tool provides clear error messages for various failure scenarios. Authentication failures occur when credentials are missing or invalid, with the message "Error: TRELLO_API_KEY and TRELLO_TOKEN must be set (check $ENV_FILE)" displayed when either API key or token is not properly configured in the environment or .env file.

Invalid card ID errors are triggered when attempting to access a non-existent or malformed card identifier. The tool validates card IDs through the extract_card_id function, which parses both direct ID inputs and full Trello URLs. When an invalid format is detected, the error "Error: Unable to extract card id from input '$raw_card'" is displayed, where $raw_card contains the user-provided input.

Missing parameter errors occur when required arguments are omitted from commands. Each command validates its parameters and responds with specific usage instructions. For example, attempting to create a card without specifying a list ID and name results in "Usage: trello_manager.sh create-card <list_id> <name> [desc]" being displayed on stderr, along with guidance on proper command syntax.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L61-L67)
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L372)
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L172)

## Error Handling Implementation

The error handling mechanism in trello_manager.sh centers around the require_credentials function, which validates the presence of essential authentication tokens before any API request. This function checks that both TRELLO_API_KEY and TRELLO_TOKEN environment variables are set, exiting with status code 1 if either is missing. The function is invoked by all trello_* wrapper functions (trello_get, trello_post, trello_put, trello_delete), ensuring consistent credential validation across all API operations.

In trello_card_parser.py, JSON parsing error handling is implemented through a try-except block that catches json.JSONDecodeError exceptions. When invalid JSON is received from the API, the script exits with a descriptive error message including the parsing exception details. The parser also checks for Trello API error responses by examining the JSON payload for "message" and "error" fields, formatting these into user-friendly error output when present.

Both scripts use stderr for error messages and exit with appropriate non-zero status codes to indicate failure. The bash script employs set -euo pipefail to catch undefined variables and command failures, while the Python parser uses sys.exit() for controlled termination with error messages.

```mermaid
flowchart TD
Start([Start Command]) --> CheckCredentials["Check API Credentials"]
CheckCredentials --> |Missing| CredentialError["Display Credential Error"]
CheckCredentials --> |Valid| MakeAPIRequest["Make API Request"]
MakeAPIRequest --> ReceiveResponse["Receive Response"]
ReceiveResponse --> |Valid JSON| ParseJSON["Parse JSON Response"]
ReceiveResponse --> |Invalid JSON| JSONParseError["Handle JSON Parse Error"]
ParseJSON --> |Contains Error Fields| APIError["Display API Error Message"]
ParseJSON --> |Success| ProcessData["Process Data"]
JSONParseError --> EndError["Exit with Error Code"]
APIError --> EndError
ProcessData --> FormatOutput["Format Output"]
FormatOutput --> EndSuccess["Exit with Success Code"]
CredentialError --> EndError
EndSuccess --> End([Exit 0])
EndError --> End([Exit 1+])
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L61-L67)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L6-L15)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L61-L67)
- [trello_manager.sh](file://scripts/trello_manager.sh#L107-L110)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L6-L15)

## Exit Code Conventions

The Trello CLI tool follows standard Unix exit code conventions, using 0 to indicate success and non-zero values to indicate various error conditions. A successful command execution always terminates with exit code 0, allowing the tool to integrate seamlessly with shell scripts and automation pipelines that rely on exit status for flow control.

Non-zero exit codes are used consistently across all error conditions. Authentication failures, missing parameters, invalid inputs, and API errors all result in exit code 1. This unified approach simplifies error handling for callers, as any non-zero exit status indicates a failure condition that should be addressed. The test suite verifies these conventions through assertions on return codes, ensuring consistent behavior across commands.

The exit code system enables robust scripting scenarios where the CLI tool can be used in conditional expressions. For example, a script can attempt an operation and branch based on the exit code, retrying authentication or providing user guidance when failures occur. This convention aligns with standard Unix tool behavior, making the Trello CLI predictable and reliable in automated environments.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L66-L67)
- [trello_manager.sh](file://scripts/trello_manager.sh#L372-L373)
- [test_card_reading.py](file://tests/test_card_reading.py#L80-L83)

## Troubleshooting Guide

For authentication problems, verify that both TRELLO_API_KEY and TRELLO_TOKEN are correctly set in the .env file or environment variables. The credentials must have appropriate permissions for the requested operations. If using an .env file, ensure it's located in the project root directory and properly formatted with KEY=VALUE pairs without quotes around the values.

Network connectivity issues can be diagnosed by checking basic API accessibility. Test the connection by running a simple command like "trello_manager.sh list-boards" and examining any timeout or connection errors. Ensure that the system has outbound access to https://api.trello.com and that no firewall or proxy is blocking the requests. Temporary network issues may be resolved by retrying the operation after a brief delay.

For malformed responses from the API, first verify that the Trello service is operational by checking the Trello status page. If the service is up, the issue may stem from rate limiting or temporary API instability. Implement retry logic with exponential backoff for transient errors. When encountering persistent malformed responses, capture the raw output by temporarily modifying the command to bypass JSON formatting (remove python3 -m json.tool) to inspect the actual response content.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L61-L67)
- [trello_manager.sh](file://scripts/trello_manager.sh#L107-L110)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L6-L15)

## Test Suite Examples

The test suite includes specific scenarios that validate error handling behavior. The test_read_card_invalid_id test verifies that the read command properly handles invalid card identifiers by asserting that the exit code is non-zero when an invalid ID like "INVALID123" is provided. This ensures the tool fails gracefully rather than hanging or producing misleading output.

Other tests in the suite validate error conditions by checking that commands return appropriate exit codes and error messages. For example, parameter validation is tested by calling commands with incomplete argument lists and verifying that usage instructions are displayed on stderr with exit code 1. The test infrastructure uses the run_command helper function to capture exit codes, stdout, and stderr, enabling comprehensive assertions on error behavior.

The test suite also verifies that error messages are properly formatted and contain sufficient information for users to diagnose issues. By testing both the content and format of error output, the suite ensures consistent user experience across different error conditions. These tests provide confidence that the error handling mechanisms work as intended and help prevent regressions in error reporting functionality.

```mermaid
sequenceDiagram
participant Test as Test Suite
participant CLI as trello_manager.sh
participant Parser as trello_card_parser.py
participant API as Trello API
Test->>CLI : run_command("read", "INVALID123")
CLI->>CLI : validate input
CLI->>CLI : extract_card_id("INVALID123")
CLI->>CLI : detect invalid ID format
CLI->>Test : return non-zero exit code
Test->>Test : assert exit_code != 0
Test->>Test : verify error message on stderr
Test->>CLI : run_command("update-card", "ZpTWAoTn")
CLI->>CLI : detect missing required parameters
CLI->>Test : display usage info on stderr
CLI->>Test : return exit code 1
Test->>Test : verify error conditions
```

**Diagram sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L80-L83)
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L372)

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L80-L83)
- [test_card_reading.py](file://tests/test_card_reading.py#L232-L256)

## User Output Modes

The tool presents errors differently in basic and detailed output modes. In basic mode, activated with the --basic or --simple flags, error messages are concise and focused on the immediate issue. The trello_card_parser.py script formats these errors to be easily readable, stripping away technical details that might confuse casual users.

In detailed output mode, which is the default for most commands, error information includes more context and technical details. When JSON parsing fails, the full exception message and response content are included to aid in debugging. API errors display both the primary message and any additional error details provided by the Trello API, giving developers comprehensive information for troubleshooting.

The output mode selection affects not only success output but also error presentation. Commands that produce JSON output in success cases will still attempt JSON formatting on error responses, falling back to raw output if formatting fails. This ensures that users receive meaningful information regardless of the output mode, with the level of detail appropriate to the selected verbosity level.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L378)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L6-L15)

## Trello API Error Response Processing

The tool processes Trello API error responses by parsing the JSON payload for specific error fields. When the API returns an error, the response typically includes a "message" field with a human-readable description and optionally an "error" field with additional details. The trello_card_parser.py script detects these fields and formats them into a coherent error message presented to the user.

Standard Trello API error responses are handled consistently across all commands. The parser checks if the JSON response contains a "message" key, indicating an API-level error rather than a parsing or connectivity issue. If present, it constructs an error message starting with "Trello error:" followed by the message content, and appends "Details:" with the error field if available. This structured approach ensures users receive clear, actionable feedback.

The error processing pipeline first attempts to parse the response as JSON, handling parsing failures separately from API errors. This two-tiered approach distinguishes between communication failures (network issues, invalid JSON) and application-level errors (invalid parameters, permission denied). By maintaining this distinction, the tool provides more precise diagnostics, helping users determine whether the issue lies with their input, credentials, or external factors.

**Section sources**
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L12-L15)
- [trello_manager.sh](file://scripts/trello_manager.sh#L107-L110)