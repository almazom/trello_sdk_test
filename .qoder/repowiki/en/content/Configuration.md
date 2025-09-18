# Configuration

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
</cite>

## Table of Contents
1. [Configuration Overview](#configuration-overview)
2. [Environment Variables](#environment-variables)
3. [Configuration Loading Mechanism](#configuration-loading-mechanism)
4. [Default Board Configuration](#default-board-configuration)
5. [Configuration Validation and Error Handling](#configuration-validation-and-error-handling)
6. [Best Practices and Security Recommendations](#best-practices-and-security-recommendations)

## Configuration Overview

The Trello CLI tool utilizes environment variables to manage configuration settings, providing a flexible and secure way to handle sensitive credentials and default values. The configuration system is implemented in the `trello_manager.sh` script, which serves as the primary interface for interacting with the Trello API. This approach allows users to customize their environment without modifying the script itself, promoting both security and ease of use across different deployment scenarios.

The configuration system follows the twelve-factor app methodology by storing configuration in the environment, separating code from configuration. This design enables the same codebase to work across different environments (development, testing, production) with minimal changes, simply by adjusting the environment variables.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L20)

## Environment Variables

The Trello CLI tool relies on three primary environment variables for configuration:

- **TRELLO_API_KEY**: The API key for authenticating with the Trello API. This key identifies the application making requests to Trello's servers.
- **TRELLO_TOKEN**: The authentication token that grants specific permissions for API operations. This token represents the user's authorization for the application to act on their behalf.
- **TRELLO_DEFAULT_BOARD**: The default board ID to use when no specific board is specified in commands that require a board context.

These environment variables are critical for the operation of the CLI tool, with the API key and token serving as authentication credentials that must be kept confidential. The default board ID provides convenience by eliminating the need to specify a board ID for every command, improving usability for users who primarily work with a single board.

The security implications of the API credentials are significant, as they grant access to a user's Trello data. If compromised, these credentials could allow unauthorized access to boards, cards, and other Trello resources. Therefore, proper management and protection of these variables are essential for maintaining data security.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L6-L10)

## Configuration Loading Mechanism

The configuration loading mechanism is implemented during the script's initialization phase in `trello_manager.sh`. The script first determines the project root directory and constructs the path to the `.env` file, which is expected to be located in the project's root directory.

The loading process uses a conditional check to determine if the `.env` file exists. If the file is present, the script uses the `source` command to load the environment variables from the file into the current shell environment. This approach allows users to store their configuration in a dedicated file while keeping the values out of version control.

After attempting to load from the `.env` file, the script extracts the configuration values using parameter expansion with default values. This ensures that if a variable is not set in the environment, it will be assigned an empty string rather than causing an error at this stage. The variables are then stored in local script variables (API_KEY, API_TOKEN, DEFAULT_BOARD_ID) for consistent use throughout the script.

This loading mechanism provides flexibility by supporting multiple configuration methods: variables can be set in the `.env` file, in the user's shell environment, or through other means such as command-line exports, with the `.env` file serving as the primary configuration source.

```mermaid
flowchart TD
Start([Script Initialization]) --> DeterminePaths["Determine Script and Project Paths"]
DeterminePaths --> ConstructEnvPath["Construct .env File Path"]
ConstructEnvPath --> CheckEnvFile{"Check if .env file exists?"}
CheckEnvFile --> |Yes| SourceEnv["source .env file"]
CheckEnvFile --> |No| SkipSource["Skip sourcing"]
SourceEnv --> ExtractVariables["Extract TRELLO_* Variables"]
SkipSource --> ExtractVariables
ExtractVariables --> InitializeScript["Initialize Script Variables"]
InitializeScript --> Ready["Script Ready for Commands"]
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L6-L15)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L6-L15)

## Default Board Configuration

The default board configuration provides a convenient way to avoid repeatedly specifying board IDs in commands. When the `TRELLO_DEFAULT_BOARD` environment variable is set, it serves as the fallback board ID for any command that requires a board context but does not receive an explicit board ID parameter.

Several commands in the Trello CLI tool implement this fallback behavior, including `board-info`, `list-lists`, `list-labels`, and `list-board-members`. For these commands, the script first checks if a board ID parameter is provided. If no parameter is given, it uses the value of `DEFAULT_BOARD_ID` (derived from `TRELLO_DEFAULT_BOARD`). If neither a parameter nor the environment variable is set, the command displays a usage message and exits with an error.

This design improves usability by reducing the amount of typing required for common operations while maintaining flexibility for users who work with multiple boards. Users can still override the default by explicitly providing a board ID parameter when needed, allowing for both convenience and precision in command execution.

The board ID parameter handling is consistent across commands, with each command validating its required parameters and providing clear error messages when necessary values are missing. This approach ensures predictable behavior and helps users understand how to properly use the CLI tool.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L16-L17)

## Configuration Validation and Error Handling

The Trello CLI tool implements robust configuration validation through the `require_credentials` function, which is called by all API interaction functions (`trello_get`, `trello_post`, `trello_put`, `trello_delete`). This function checks whether both `API_KEY` and `API_TOKEN` are set and non-empty. If either credential is missing, the function outputs an error message to stderr and exits with a non-zero status code.

The error message specifically directs users to check the `.env` file, providing clear guidance on where to set the required credentials. This immediate validation prevents API calls from being made with incomplete authentication, avoiding potentially confusing HTTP error responses from the Trello API.

For commands that require a board ID, validation occurs within each specific command function. When a board ID is required but not provided (and no default is available), the command displays a usage message that explains the required parameters and mentions the option to set `TRELLO_DEFAULT_BOARD` in the `.env` file. This contextual help improves the user experience by providing relevant information at the point of failure.

The validation strategy follows a fail-fast approach, checking for missing configuration as early as possible in the execution flow. This design minimizes wasted computation and provides immediate feedback to users, helping them resolve configuration issues quickly.

```mermaid
flowchart TD
StartCommand([Command Execution]) --> CheckCredentials["Call require_credentials()"]
CheckCredentials --> AreCredentialsSet{"API_KEY and API_TOKEN set?"}
AreCredentialsSet --> |No| ShowError["Show error message<br>Exit with error code"]
AreCredentialsSet --> |Yes| ExecuteCommand["Execute API command"]
ExecuteCommand --> CheckBoardID{"Board ID required?"}
CheckBoardID --> |No| Complete["Command Complete"]
CheckBoardID --> |Yes| HasBoardID{"Board ID parameter provided?"}
HasBoardID --> |Yes| UseProvidedID["Use provided board ID"]
HasBoardID --> |No| HasDefault{"TRELLO_DEFAULT_BOARD set?"}
HasDefault --> |Yes| UseDefaultID["Use default board ID"]
HasDefault --> |No| ShowUsage["Show usage message<br>Exit with error code"]
UseProvidedID --> Complete
UseDefaultID --> Complete
ShowUsage --> Complete
ShowError --> Complete
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L20-L25)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L20-L25)

## Best Practices and Security Recommendations

When managing configuration for the Trello CLI tool, several best practices should be followed to ensure both security and usability. First, the `.env` file containing sensitive credentials should be added to the `.gitignore` file to prevent accidental exposure in version control systems. This practice is critical for protecting API tokens and keys from being shared publicly.

For different environments (development, testing, production), separate `.env` files can be maintained, with appropriate values for each context. Environment-specific configuration files (e.g., `.env.development`, `.env.production`) can be used, with the appropriate file being sourced based on the current environment.

Security recommendations include treating the API token as a password and never sharing it. The token should be regenerated immediately if there is any suspicion of compromise. Users should also follow the principle of least privilege when generating tokens, granting only the permissions necessary for the intended operations.

For team environments, consider using a secure secret management solution rather than sharing `.env` files directly. Each team member should generate their own API token with appropriate permissions, rather than sharing a single token.

When deploying the CLI tool in automated environments (such as CI/CD pipelines), environment variables should be set through the platform's secret management features rather than being stored in files. Most CI/CD platforms provide secure ways to inject environment variables without exposing them in logs or configuration files.

Regular rotation of API tokens is recommended as a security best practice, even in the absence of suspected compromise. This reduces the window of opportunity for any potential misuse of credentials.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L6-L15)