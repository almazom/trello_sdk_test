# Development Guide

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh)
- [test_card_reading.py](file://tests/test_card_reading.py)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [TODO.md](file://TODO.md)
</cite>

## Table of Contents
1. [Code Structure and Architecture](#code-structure-and-architecture)
2. [Command Pattern Implementation](#command-pattern-implementation)
3. [Adding New Commands](#adding-new-commands)
4. [Extending Trello API Functionality](#extending-trello-api-functionality)
5. [Testing New Features](#testing-new-features)
6. [Bash Scripting Best Practices](#bash-scripting-best-practices)
7. [Code Style and Documentation](#code-style-and-documentation)
8. [Planned Features and Development Priorities](#planned-features-and-development-priorities)
9. [Recommended Enhancements](#recommended-enhancements)

## Code Structure and Architecture

The Trello CLI tool follows a modular architecture with clear separation of concerns. The core functionality is implemented in `trello_manager.sh`, which serves as the main entry point and command dispatcher. The script is organized into several key sections: configuration and setup, utility functions, API wrappers, command implementations, and the main command dispatch logic.

The architecture leverages bash functions to encapsulate specific operations, with each command implemented as a separate function prefixed with `command_`. This pattern promotes code reusability and maintainability. The script also includes specialized components like `trello_card_parser.py` for processing JSON responses into human-readable formats, demonstrating a hybrid approach that combines bash scripting with Python for complex data manipulation.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L0-L541)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L0-L36)

## Command Pattern Implementation

The Trello CLI tool implements a command pattern through a combination of function naming conventions and a central dispatch mechanism. Each command is implemented as a dedicated bash function following the naming convention `command_<command_name>`. These functions handle the specific logic for their respective operations, including parameter validation, API calls, and response processing.

The dispatch mechanism is implemented using a bash `case` statement that maps command-line arguments to their corresponding functions. This approach provides a clean separation between command routing and implementation, making it easy to add new commands without modifying the core dispatch logic.

```mermaid
flowchart TD
Start([Command Execution]) --> ParseCommand["Parse Command-Line Arguments"]
ParseCommand --> Dispatch["Dispatch to Command Function"]
subgraph CommandFunctions
command_list_boards["command_list_boards()"]
command_board_info["command_board_info()"]
command_list_lists["command_list_lists()"]
command_list_cards["command_list_cards()"]
command_create_card["command_create_card()"]
command_update_card["command_update_card()"]
command_read["command_read()"]
command_card_info["command_card_info()"]
end
Dispatch --> command_list_boards
Dispatch --> command_board_info
Dispatch --> command_list_lists
Dispatch --> command_list_cards
Dispatch --> command_create_card
Dispatch --> command_update_card
Dispatch --> command_read
Dispatch --> command_card_info
command_list_boards --> API["Make Trello API Call"]
command_board_info --> API
command_list_lists --> API
command_list_cards --> API
command_create_card --> API
command_update_card --> API
command_read --> API
command_card_info --> API
API --> ProcessResponse["Process API Response"]
ProcessResponse --> Output["Generate Output"]
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L507-L540)
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L496)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L540)

## Adding New Commands

To add a new command to the Trello CLI tool, follow these steps that maintain consistency with the existing code pattern:

1. **Implement the command function**: Create a new function in `trello_manager.sh` with the naming convention `command_<command_name>`. The function should include parameter validation, appropriate API calls using the provided wrapper functions (`trello_get`, `trello_post`, etc.), and proper error handling.

2. **Add usage documentation**: Update the `print_help()` function to include the new command in the help output, following the existing format with command syntax, description, and examples.

3. **Register the command**: Add the command to the main `case` statement at the end of the script, mapping the command name to the corresponding function.

4. **Implement parameter handling**: For commands with complex parameter requirements, follow the pattern used in `command_update_card()` which processes command-line arguments with a `while` loop and `case` statement to handle flags like `--name` and `--desc`.

When implementing new commands, ensure they follow the established patterns for error reporting (using `>&2` for error messages and appropriate exit codes) and parameter validation (checking for required arguments and providing clear usage instructions).

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L263-L270)
- [trello_manager.sh](file://scripts/trello_manager.sh#L507-L540)
- [trello_manager.sh](file://scripts/trello_manager.sh#L50-L75)

## Extending Trello API Functionality

Extending the tool to support additional Trello API endpoints involves creating new command functions that leverage the existing API wrapper functions. The script already provides four wrapper functions (`trello_get`, `trello_post`, `trello_put`, `trello_delete`) that handle authentication and common request parameters, making it straightforward to add support for new endpoints.

To implement a new API feature:
1. Identify the appropriate Trello API endpoint and HTTP method
2. Create a new `command_<feature_name>` function
3. Use the corresponding API wrapper function (`trello_get`, `trello_post`, etc.) with the endpoint path and required parameters
4. Process the response appropriately, potentially using `python3 -m json.tool` for pretty-printing JSON responses

For example, to add support for managing attachments, you would implement functions like `command_add_attachment()` and `command_list_attachments()` that call the appropriate Trello API endpoints. The existing command functions for labels and checklists serve as excellent models for implementing similar functionality.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L100-L130)
- [trello_manager.sh](file://scripts/trello_manager.sh#L408-L420)
- [trello_manager.sh](file://scripts/trello_manager.sh#L440-L483)

## Testing New Features

The project includes a comprehensive testing framework that combines bash and Python testing approaches. To write tests for new features, follow the patterns established in the existing test files:

1. **For bash integration tests**: Use the pattern in `test_trello_manager.sh` which implements a test runner with assertion helpers (`assert_contains`, `assert_equals`). Tests should cover setup, execution, and teardown, with proper error handling and reporting.

2. **For Python-based functional tests**: Follow the pytest pattern in `test_card_reading.py` which uses fixtures, parameterized tests, and comprehensive assertions. The test class `TestCardReading` demonstrates how to test both basic functionality and edge cases.

When writing tests for new commands:
- Implement positive tests that verify correct behavior with valid inputs
- Include negative tests that verify proper error handling for invalid inputs
- Test edge cases and boundary conditions
- Ensure tests are idempotent and clean up any resources they create

The testing framework already includes a `setup()` and `teardown()` mechanism in `test_trello_manager.sh` that creates and cleans up a test list, which can be extended to support testing of new features.

```mermaid
flowchart TD
Start([Test Execution]) --> Setup["Setup Test Environment"]
subgraph TestCases
TC1["Test Card Creation"]
TC2["Test Card Reading"]
TC3["Test Card Update"]
TC4["Test Card Archiving"]
TC5["Test Label Management"]
end
Setup --> TC1
Setup --> TC2
Setup --> TC3
Setup --> TC4
Setup --> TC5
TC1 --> Execute["Execute Command"]
TC2 --> Execute
TC3 --> Execute
TC4 --> Execute
TC5 --> Execute
Execute --> Validate["Validate Output"]
Validate --> Assert["Run Assertions"]
Assert --> Report["Report Results"]
Report --> Teardown["Teardown Test Environment"]
```

**Diagram sources**
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L0-L278)
- [test_card_reading.py](file://tests/test_card_reading.py#L0-L276)

**Section sources**
- [test_trello_manager.sh](file://scripts/test_trello_manager.sh#L0-L278)
- [test_card_reading.py](file://tests/test_card_reading.py#L0-L276)

## Bash Scripting Best Practices

The Trello CLI tool exemplifies several best practices for robust bash scripting:

1. **Strict error handling**: The script begins with `set -euo pipefail` which enforces strict error checking:
   - `set -e`: Exit immediately if a command exits with a non-zero status
   - `set -u`: Treat unset variables as an error
   - `set -o pipefail`: Return the exit status of the last command in a pipeline that failed

2. **Proper variable quoting**: All variable expansions are properly quoted to prevent word splitting and pathname expansion, following the pattern `"${variable:-}"` for default values.

3. **Input validation**: Commands include comprehensive parameter validation with clear error messages and usage instructions, ensuring robust error handling.

4. **Security considerations**: The script properly handles user input and uses `--data-urlencode` for curl parameters to prevent injection issues.

5. **Code organization**: Functions are well-organized and documented, with clear separation between utility functions, API wrappers, and command implementations.

When extending the codebase, maintain these practices by always quoting variables, validating inputs, using descriptive function and variable names, and including comprehensive error handling.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L2)
- [trello_manager.sh](file://scripts/trello_manager.sh#L169-L213)
- [trello_manager.sh](file://scripts/trello_manager.sh#L215-L270)

## Code Style and Documentation

To maintain consistency with the existing code style and documentation, follow these guidelines:

1. **Function naming**: Use the `command_<name>` prefix for all command functions, with descriptive names that clearly indicate the function's purpose.

2. **Parameter handling**: Follow the pattern of using local variables with default values (`local var="${1:-}"`) and comprehensive validation at the beginning of functions.

3. **Error reporting**: Use `echo "Error message" >&2` for error messages and provide clear usage instructions. Exit with appropriate status codes (1 for errors, 0 for success).

4. **Documentation**: Include usage information in the `print_help()` function, following the existing format with command syntax, description, and examples. Add comments to complex functions explaining their purpose and logic.

5. **Code formatting**: Maintain consistent indentation (4 spaces) and follow the existing code structure. Group related functions together and use blank lines to separate logical sections.

6. **Help system**: Ensure all new commands are documented in the help output, with clear examples that demonstrate common use cases.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L50-L75)
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L540)

## Planned Features and Development Priorities

Based on the TODO.md file, the development roadmap includes several key priorities:

1. **Phase 2: Test and Implement CRUD** - Complete the implementation of the delete operation testing, which is currently marked as incomplete in the TODO list.

2. **Phase 3: Cleanup** - Finalize the test suite by committing all changes to the repository, ensuring the complete test suite is version controlled.

3. **TDD Process** - Continue following the Test-Driven Development approach demonstrated in the TODO list, where tests are written before implementation to ensure comprehensive test coverage.

The TODO.md file indicates that the project has successfully implemented the initial phases of setup and basic CRUD operations, with the current focus on completing the testing framework and ensuring proper cleanup procedures.

**Section sources**
- [TODO.md](file://TODO.md#L0-L22)

## Recommended Enhancements

Based on the current codebase and Trello API capabilities, the following enhancements are recommended:

1. **Attachment Management**: Implement commands to add, list, and remove attachments from cards, leveraging the Trello API's attachment endpoints.

2. **Custom Field Support**: Add functionality to read and update custom fields on cards, which would extend the tool's capabilities for teams using Trello's custom field feature.

3. **Bulk Operations**: Implement commands for bulk operations, such as moving multiple cards at once or updating multiple cards with the same label.

4. **Search Functionality**: Add a search command to find cards by name, description, or other criteria across boards.

5. **Webhook Management**: Implement commands to create, list, and delete webhooks for automated integrations.

6. **Power-Up Integration**: Add support for interacting with Trello Power-Ups and their specific features.

These enhancements would build upon the existing command pattern and API wrapper architecture, maintaining consistency with the current codebase while significantly expanding the tool's functionality.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L0-L541)
- [TODO.md](file://TODO.md#L0-L22)