# Testing Strategy

<cite>
**Referenced Files in This Document**   
- [test_card_reading.py](file://tests/test_card_reading.py)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md)
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh)
</cite>

## Table of Contents
1. [Test Suite Architecture](#test-suite-architecture)
2. [Core Test File: test_card_reading.py](#core-test-file-test_card_readingpy)
3. [Integration Testing with Bash Scripts](#integration-testing-with-bash-scripts)
4. [Running the Test Suite](#running-the-test-suite)
5. [Test Coverage Analysis](#test-coverage-analysis)
6. [Limitations and Improvement Suggestions](#limitations-and-improvement-suggestions)
7. [Test Results Tracking](#test-results-tracking)

## Test Suite Architecture

The Trello CLI tool employs a dual-layered testing strategy combining Python-based unit and integration testing with bash-based end-to-end integration testing. The architecture leverages pytest for structured, maintainable Python tests while utilizing bash scripts for system-level integration testing that validates the complete command-line interface.

Python tests in the `tests/` directory focus on validating specific functionality of the CLI commands, particularly the card reading features. These tests use subprocess to invoke the `trello_manager.sh` script and validate both exit codes and output formats. The bash test script `scripts/test_trello_manager.sh` provides a complementary integration testing framework that exercises multiple commands in sequence, verifying workflow integrity.

This hybrid approach allows for both granular testing of individual features and comprehensive validation of user workflows, ensuring reliability across different levels of the application stack.

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L1-L276)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L278)

## Core Test File: test_card_reading.py

The `test_card_reading.py` file implements a comprehensive test suite for the Trello card reading functionality using pytest. This test class validates both basic card reading and detailed information retrieval across various formats and error conditions.

The test suite includes validation for multiple aspects of card reading functionality:
- Basic card reading with proper formatting (name, description, URL)
- URL parsing from full Trello URLs
- Error handling for invalid card IDs
- Detailed card information retrieval in JSON format
- Full card details with checklists and comments
- Output formatting readability

Each test method uses a fixture to set up the test environment and a helper method `run_command` to execute the `trello_manager.sh` script with specified arguments, capturing exit codes, stdout, and stderr for validation.

```mermaid
classDiagram
class TestCardReading {
+script_dir Path
+trello_manager Path
+test_card_id str
+test_card_url str
+setup() None
+run_command(*args : str) tuple[int, str, str]
+test_read_card_basic() None
+test_read_card_with_url() None
+test_read_card_invalid_id() None
+test_details_basic() None
+test_details_full_with_sections() None
+test_card_with_labels() None
+test_card_with_attachments() None
+test_output_format_readability() None
}
```

**Diagram sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L15-L276)

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L15-L276)

## Integration Testing with Bash Scripts

The integration testing approach complements the Python-based tests by validating end-to-end command execution and workflow integrity. The `test_trello_manager.sh` script implements a comprehensive test runner that exercises multiple CLI commands in sequence, verifying that they work together as expected.

This bash-based test suite includes tests for:
- Card creation and verification
- Card reading functionality
- Card updates (name and description)
- Card archiving
- Label management (creation, assignment, removal, deletion)

The test framework includes setup and teardown functions that manage a dedicated test list in Trello, ensuring tests have a consistent environment. The setup function either finds or creates a test list, while the teardown function archives it after tests complete, maintaining a clean state.

The test runner provides detailed output for each test, indicating success or failure with appropriate messaging. It uses `jq` for JSON parsing and validation, ensuring that API responses are properly structured.

```mermaid
sequenceDiagram
participant TestScript
participant TrelloManager
participant TrelloAPI
TestScript->>TestScript : setup()
TestScript->>TrelloManager : list-lists
alt Test list exists
TrelloManager-->>TestScript : Return list info
else Create test list
TestScript->>TrelloManager : create-list
TrelloManager-->>TestScript : New list ID
end
TestScript->>TrelloManager : create-card
TrelloManager->>TrelloAPI : POST /cards
TrelloAPI-->>TrelloManager : Card data
TrelloManager-->>TestScript : Card ID
TestScript->>TrelloManager : read card_id
TrelloManager->>TrelloAPI : GET /cards/card_id
TrelloAPI-->>TrelloManager : Card data
TrelloManager-->>TestScript : Formatted output
TestScript->>TrelloManager : archive-card card_id
TrelloManager->>TrelloAPI : PUT /cards/card_id
TrelloAPI-->>TrelloManager : Success
TrelloManager-->>TestScript : Confirmation
TestScript->>TestScript : teardown()
TestScript->>TrelloManager : archive-list list_id
```

**Diagram sources**
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L278)
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L541)

**Section sources**
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L278)

## Running the Test Suite

To execute the Python-based test suite, navigate to the project root directory and run:

```bash
python3 -m pytest tests/test_card_reading.py -v
```

This command runs all tests in the `test_card_reading.py` file with verbose output, showing the result of each individual test. The tests will automatically locate and execute the `trello_manager.sh` script using the relative path configuration in the test file.

For the bash integration tests, execute:

```bash
bash scripts/test_trello_manager.sh
```

Before running either test suite, ensure that the `.env` file in the project root contains valid Trello API credentials:

```bash
TRELLO_API_KEY=your_api_key_here
TRELLO_TOKEN=your_token_here
TRELLO_DEFAULT_BOARD=your_board_id_here
```

The Python test suite can be run independently and focuses on specific functionality validation, while the bash test suite requires a live Trello connection and performs actual API operations, making it suitable for integration testing in development environments.

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L275-L276)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L278)

## Test Coverage Analysis

The test suite provides comprehensive coverage for critical functionality in the Trello CLI tool, with particular emphasis on output formatting, JSON parsing, and error handling.

For output formatting, tests validate:
- Proper display of card name with matching dash separator
- Correct placement of empty lines between sections
- Appropriate URL display format
- Handling of empty descriptions with "[No description]" placeholder

JSON parsing and structure validation covers:
- Basic card information fields (name, description, URL)
- Full card details with metadata (idList, idBoard, closed status)
- Checklist structure with items and completion states
- Comment structure with creator information
- Label and attachment data when present

Error handling is tested for:
- Invalid card IDs (should return non-zero exit code)
- Proper error message display on stderr
- Graceful handling of API errors

The test suite also verifies URL parsing functionality, ensuring that both direct card IDs and full Trello URLs are correctly processed to extract the card identifier.

```mermaid
flowchart TD
A[Test Coverage Areas] --> B[Output Formatting]
A --> C[JSON Parsing]
A --> D[Error Handling]
A --> E[URL Parsing]
B --> B1[Name and dash separator]
B --> B2[Empty line placement]
B --> B3[URL display format]
B --> B4[Empty description handling]
C --> C1[Basic card fields]
C --> C2[Full card metadata]
C --> C3[Checklist structure]
C --> C4[Comment structure]
C --> C5[Label and attachment data]
D --> D1[Invalid card IDs]
D --> D2[Error message output]
D --> D3[API error handling]
E --> E1[URL to card ID extraction]
E --> E2[Direct ID handling]
```

**Diagram sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L39-L232)
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L541)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L36)

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L39-L232)

## Limitations and Improvement Suggestions

While the current testing approach provides solid coverage, several limitations exist that could be addressed to improve reliability and comprehensiveness.

The primary limitation is the reliance on external API calls during testing, which makes tests dependent on network connectivity and Trello service availability. This also means tests cannot be run in isolated environments without API access. Implementing a mocking framework to simulate API responses would enable offline testing and faster execution.

The test suite currently focuses on a single card ID for most tests, which may not capture edge cases present in different card configurations. Expanding test coverage to include cards with various configurations (no description, multiple checklists, many comments, special characters) would improve robustness.

The bash integration test could be enhanced with better error recovery. If a test fails early, subsequent tests may not execute, potentially missing important validation. Implementing independent test cases with proper setup/teardown for each would improve reliability.

Additional test categories that would enhance coverage include:
- Authentication failure scenarios
- Rate limiting behavior
- Network timeout handling
- Configuration file parsing errors
- Cross-platform compatibility (macOS, Linux, WSL)

Implementing a continuous integration (CI) pipeline would automate test execution and provide consistent validation across development environments.

**Section sources**
- [test_card_reading.py](file://tests/test_card_reading.py#L1-L276)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L1-L278)

## Test Results Tracking

The `TEST_SUMMARY.md` file serves as a comprehensive test results tracking document that summarizes the test suite implementation and outcomes. This markdown file provides an overview of test coverage, including detailed descriptions of scenarios covered across basic card reading, detailed information retrieval, full card details, data validation, and error handling.

The document includes specific examples of command usage and expected output formats, serving as both a verification tool and user documentation. It clearly outlines the functionality verified by automated tests and provides recommendations for manual testing to complement automated coverage.

The test summary also tracks the status of individual tests, documenting that all eight tests in the suite have passed successfully. It includes a section for next steps, indicating the completion of automated testing and recommending manual verification and potential CI/CD integration.

This document functions as a living record of test results, providing transparency into the quality and reliability of the Trello CLI tool while guiding future testing efforts.

**Section sources**
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md#L1-L105)