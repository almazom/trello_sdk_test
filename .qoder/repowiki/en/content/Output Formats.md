# Output Formats

<cite>
**Referenced Files in This Document**  
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [TEST_SUMMARY.md](file://tests/TEST_SUMMARY.md)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Primary Output Formats](#primary-output-formats)
3. [Basic Card Reading Format](#basic-card-reading-format)
4. [Detailed Card Information Format](#detailed-card-information-format)
5. [Full Card Details Format](#full-card-details-format)
6. [Integration Between Components](#integration-between-components)
7. [Error Handling in Output Processing](#error-handling-in-output-processing)
8. [Customization and Extensions](#customization-and-extensions)

## Introduction

The Trello CLI tool provides multiple output formats for card information retrieval, designed to serve different use cases and user preferences. The system implements three primary output formats: a basic human-readable format processed by `trello_card_parser.py`, a detailed JSON format for programmatic consumption, and a comprehensive multi-section format that includes checklists and comments. This documentation explains the implementation details, usage conditions, and integration between components that enable these diverse output capabilities.

## Primary Output Formats

The Trello CLI tool supports three distinct output formats for card information:

1. **Basic Card Reading Format**: A human-readable format that displays the card name, description, and URL in a clean, formatted layout
2. **Detailed Card Information Format**: JSON output containing comprehensive card metadata including members, labels, and attachments
3. **Full Card Details Format**: Multi-section output with separate sections for card details, checklists, and comments/actions

These formats are accessible through different command-line options and serve different purposes based on the user's needs for readability, programmatic processing, or completeness of information.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_manager.sh](file://scripts/trello_manager.sh#L330-L366)

## Basic Card Reading Format

The basic card reading format provides a clean, human-readable output optimized for quick viewing of essential card information. This format displays the card name, description, and URL in a structured layout with visual separation between elements.

When the `--basic` or `--simple` flag is used with the `read` or `show` command, the system retrieves minimal card data and processes it through the `trello_card_parser.py` script to produce formatted output. The resulting format includes:

- The card name on the first line
- A line of dashes matching the name's length for visual separation
- The card description (or "[No description]" if empty)
- A blank line followed by the card URL

This format is activated by using the `--basic` flag with the read command, as shown in the example:
```
trello_manager.sh read --basic ZpTWAoTn
```

The basic format prioritizes readability over completeness, making it ideal for quick reference or integration into scripts where minimal output is preferred.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L0-L35)

## Detailed Card Information Format

The detailed card information format provides comprehensive card data in JSON format, suitable for programmatic processing and integration with other tools. This format is the default output for the `card-info` and `details` commands when no additional flags are specified.

The detailed format includes essential card metadata such as:
- Card ID, name, and description
- Short URL and last activity date
- List and board identifiers
- Closed status
- Member information with full names and usernames

When the `--full` or `--all` flag is added to the `card-info` or `details` command, the output expands to include additional sections for checklists and comments/actions. This comprehensive format provides complete card information in a structured JSON format that can be easily parsed by other applications.

The detailed format strikes a balance between information completeness and processing efficiency, making it suitable for automation scripts and integrations that require more than basic card information but don't need the full multi-section output.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L330-L366)

## Full Card Details Format

The full card details format provides the most comprehensive information about a Trello card through a multi-section output structure. This format is the default behavior when using the `read`, `show`, or `--read_card` commands without the `--basic` flag.

The output is organized into three clearly delineated sections:

1. **CARD DETAILS**: Complete card information in JSON format, including all fields such as labels, attachments, members, due dates, and board information
2. **CHECKLISTS**: All checklists associated with the card, showing items and their completion states
3. **COMMENTS AND ACTIONS**: All comments on the card and significant actions (like list movements) with creator information

Each section is separated by clear header text and blank lines, making the information easy to scan and parse visually. The JSON output is formatted using Python's json.tool module for improved readability, with fallback to raw output if JSON formatting fails.

This format is ideal for users who need complete information about a card's history, content, and context, providing a comprehensive view that goes beyond the basic card attributes.

```mermaid
flowchart TD
Start["read/show command"] --> CheckFlag{"--basic flag?"}
CheckFlag --> |Yes| BasicFlow["Retrieve minimal card data"]
CheckFlag --> |No| FullFlow["Retrieve complete card data"]
BasicFlow --> Parse["Pipe to trello_card_parser.py"]
Parse --> Output["Formatted text output"]
FullFlow --> Section1["=== CARD DETAILS ===\\nFull card JSON"]
Section1 --> Section2["=== CHECKLISTS ===\\nChecklists JSON"]
Section2 --> Section3["=== COMMENTS AND ACTIONS ===\\nActions JSON"]
Section3 --> Display["Display multi-section output"]
```

**Diagram sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)

## Integration Between Components

The output formatting system relies on tight integration between the `trello_manager.sh` script and the `trello_card_parser.py` Python script. This integration enables the transformation of raw JSON API responses into human-readable formatted output.

The primary integration mechanism uses environment variables and Unix pipes to pass data between components. When the basic output format is requested, the shell script sets the `CARD_ORIGINAL` environment variable with the original card identifier (ID or URL) and pipes the JSON response from the Trello API to the Python parser:

```bash
trello_get "/cards/$card_id" \
  --data-urlencode "fields=name,desc,shortUrl,dateLastActivity" \
  --data-urlencode "members=false" | CARD_ORIGINAL="$raw_card" python3 "$SCRIPT_DIR/trello_card_parser.py"
```

The `trello_card_parser.py` script reads from standard input, processes the JSON response, and generates formatted text output. It uses the `CARD_ORIGINAL` environment variable as a fallback for the URL when the API response doesn't include a short URL, ensuring the output always contains a valid link to the card.

This integration pattern allows the shell script to handle API communication and authentication while delegating the formatting logic to a specialized Python component, following the Unix philosophy of doing one thing well.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L0-L35)

## Error Handling in Output Processing

The output processing system implements comprehensive error handling to ensure robust operation under various failure conditions. Both the shell script and Python parser include multiple layers of error detection and recovery.

In `trello_card_parser.py`, the error handling begins with validation of the input response:
- Empty responses trigger an immediate error exit
- JSON parsing failures are caught and reported with the original response content
- Trello API error messages (indicated by "message" field in response) are extracted and displayed

The parser gracefully handles missing fields by providing appropriate defaults:
- Missing name field uses `CARD_ORIGINAL` environment variable as fallback
- Missing description displays "[No description]"
- Missing URL uses `CARD_ORIGINAL` as the link target

The shell script also implements error handling:
- Invalid card IDs or URLs are detected before API calls
- Missing credentials are checked before any API request
- Command-line argument validation prevents improper usage

When JSON formatting fails during the full details output, the system falls back to displaying the raw response with `cat`, ensuring that users always receive the underlying data even if formatting fails.

This multi-layered approach to error handling ensures that the tool provides meaningful feedback in error conditions while maintaining availability of the underlying data.

**Section sources**
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L0-L35)
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)

## Customization and Extensions

The output formatting system provides several opportunities for customization and extension to meet specific user requirements. The modular design separates data retrieval from presentation, enabling targeted modifications without affecting core functionality.

Potential customization points include:

1. **Parser Modifications**: The `trello_card_parser.py` script can be extended to support additional formatting options, such as:
   - Different visual styles for the name/description separator
   - Inclusion of additional card fields (due dates, labels, etc.)
   - Custom date formatting for last activity
   - Support for markdown or other output formats

2. **New Output Formats**: Additional format options could be added to the `read` command, such as:
   - `--markdown` for markdown-formatted output
   - `--compact` for single-line summary output
   - `--table` for tabular presentation of multiple cards

3. **Configuration Options**: Environment variables or configuration files could be implemented to allow users to set default output formats and preferences.

4. **Template System**: A template-based approach could be introduced to allow complete customization of the output format through user-defined templates.

The current implementation already demonstrates good extensibility through its use of separate scripts for different concerns and clear command-line interfaces, making it straightforward to add new formatting options while maintaining backward compatibility.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L368-L398)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L0-L35)