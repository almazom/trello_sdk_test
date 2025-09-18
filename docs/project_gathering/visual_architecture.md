# Visual Architecture and Data Flow Diagrams
**Document ID:** TM-VISUAL-2025-005
**Analyst:** Peter, Senior Code Archaeologist
**Date:** September 18, 2025
**Subject:** Comprehensive visual schemas showing architecture, data flow, and component relationships

## System Architecture Overview

### 1. **High-Level System Architecture**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              Trello Manager CLI System                          │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                         User Interface Layer                              │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │   Command Line  │  │   Help System   │  │  Error Handling │         │   │
│  │  │     Interface   │  │   & Usage Docs  │  │    & Messages   │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                      Command Processing Layer                           │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Command Router │  │  Args Parser    │  │  Input Validator │         │   │
│  │  │   (case stmt)   │  │   & Handler     │  │   & Converter    │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        API Abstraction Layer                             │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │   HTTP Client   │  │   Auth Manager  │  │   Error Handler │         │   │
│  │  │   (curl)        │  │   & Cred Store  │  │   & Recovery    │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        External Dependencies                            │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Trello REST    │  │   Python JSON    │  │   Environment   │         │   │
│  │  │      API        │  │    Processor     │  │   Configuration  │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 2. **Component Interaction Flow**

```
User Input → Command Recognition → Parameter Processing → API Call → Response Processing → Output Display
    ↓              ↓                  ↓                ↓          ↓                ↓
CLI Args   → Case Statement     → Argument Parser   → trello_*() → JSON Parser     → Formatted Display
    │              │                  │                │          │                │
"read card"  → command_read()    → extract_card_id() → trello_get()→ Python/Shell   → User Output
    │              │                  │                │          │                │
    └──────────────┴──────────────────┴────────────────┴──────────┴────────────────┘
                          │
                  Error Handling
                          ↓
            ┌─────────────────────────┐
            │     Error Messages      │
            └─────────────────────────┘
```

### 3. **Data Flow Architecture**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   User Input    │───▶│ Command Router  │───▶│ API Processor   │───▶│ Trello Service  │
│   (CLI Args)    │    │  (case stmt)    │    │  (trello_*)     │    │   (REST API)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
       ▲                         │                         │                         │
       │                         ▼                         ▼                         ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  User Output    │◀───│ Output Formatter │◀───│ Response Parser │◀───│   JSON Data     │
│   (Display)     │    │  (Python/Shell)  │    │  (JSON/Text)    │    │   (Response)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Command Processing Architecture

### 4. **Command Dispatcher Pattern**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                             Main Command Dispatcher                           │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  COMMAND="${1:-help}"                                                           │
│  shift || true                                                                  │
│                                                                                 │
│  case "$COMMAND" in                                                             │
│    help|-h|--help)                 print_help ;;                               │
│    read|show|--read_card)         command_read "$@" ;;                        │
│    create-card)                    command_create_card "$@" ;;                 │
│    update-card)                    command_update_card "$@" ;;                 │
│    move-card)                      command_move_card "$@" ;;                  │
│    archive-card)                   command_archive_card "$@" ;;                │
│    list-cards)                     command_list_cards "$@" ;;                  │
│    list-boards)                    command_list_boards "$@" ;;                 │
│    list-lists)                     command_list_lists "$@" ;;                  │
│    list-labels)                    command_list_labels "$@" ;;                 │
│    create-label)                   command_create_label "$@" ;;                │
│    add-label)                      command_add_label "$@" ;;                  │
│    remove-label)                   command_remove_label "$@" ;;               │
│    *)                              echo "Unknown command: $COMMAND" ;;         │
│  esac                                                                             │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 5. **Command Implementation Pattern**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                         Command Implementation Template                        │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  command_<name>() {                                                             │
│    # Input Validation                                                          │
│    local param1="${1:-}"                                                         │
│    if [[ -z "$param1" ]]; then                                                  │
│      echo "Usage: trello_manager.sh <name> <param1>" >&2                        │
│      exit 1                                                                     │
│    fi                                                                            │
│                                                                                 │
│    # Argument Processing                                                        │
│    shift || true                                                                │
│    local processed_param                                                       │
│    processed_param="$(extract_card_id "$param1")"                             │
│                                                                                 │
│    # API Call                                                                  │
│    local response                                                               │
│    response=$(trello_get "/cards/$processed_param")                             │
│                                                                                 │
│    # Output Processing                                                         │
│    echo "$response" | python3 -m json.tool 2>/dev/null || cat                  │
│  }                                                                              │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## API Integration Architecture

### 6. **HTTP Method Abstraction Layer**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                          API Abstraction Layer                                 │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                    trello_get() - GET Requests                            │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │ Auth Validation│  │  URL Building   │  │  Curl Execution │         │   │
│  │  │   (credentials) │  │   & Parameters   │  │   & Response   │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                   trello_post() - POST Requests                          │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │ Auth Validation│  │  Data Encoding   │  │  Curl Execution │         │   │
│  │  │   (credentials) │  │   & Payload      │  │   & Response   │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                   trello_put() - PUT Requests                           │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │ Auth Validation│  │  Data Encoding   │  │  Curl Execution │         │   │
│  │  │   (credentials) │  │   & Payload      │  │   & Response   │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                 trello_delete() - DELETE Requests                       │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │ Auth Validation│  │  URL Building   │  │  Curl Execution │         │   │
│  │  │   (credentials) │  │   & Parameters   │  │   & Response   │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 7. **Request Processing Pipeline**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Command Args  │───▶│  URL Builder    │───▶│  Curl Request   │───▶│  Trello API    │
│   & Parameters  │    │  & Encoder      │    │  Execution      │    │  Endpoint       │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
       │                        │                        │                        │
       │                        │                        │                        │
       ▼                        ▼                        ▼                        ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Auth Manager   │    │  Parameter      │    │  Response       │    │  JSON Response  │
│  & Validator    │    │  Processing     │    │  Handler        │    │  Processing     │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
                                     │                        │
                                     │                        │
                                     ▼                        ▼
                            ┌─────────────────┐    ┌─────────────────┐
                            │  HTTP Headers   │    │  Error Handler  │
                            │  & Options      │    │  & Formatter    │
                            └─────────────────┘    └─────────────────┘
```

## Testing Architecture

### 8. **Testing Ecosystem**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                             Testing Ecosystem                                   │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                     Shell Script Tests (Bash)                             │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Integration    │  │  End-to-End     │  │  Live API       │         │   │
│  │  │   Tests         │  │   Tests         │  │   Tests         │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                      Python Unit Tests                                 │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  pytest         │  │  Output         │  │  Function       │         │   │
│  │  │  Framework      │  │  Validation     │  │  Testing        │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                       Test Infrastructure                                │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Setup/Teardown │  │  Assertion       │  │  Test Data      │         │   │
│  │  │   Management    │  │  Framework       │  │  Management     │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 9. **Test Execution Flow**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Test Runner    │───▶│  Environment    │───▶│  Test Case      │───▶│  Command        │
│  (main function)│    │  Setup          │    │  Execution      │    │  Invocation    │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
       │                        │                        │                        │
       │                        │                        │                        │
       ▼                        ▼                        ▼                        ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Test Result    │    │  Test Data      │    │  Response       │    │  Assertion      │
│  Aggregation    │    │  Creation       │    │  Validation     │    │  Verification  │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Data Flow Patterns

### 10. **Data Processing Pipeline**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  User Input     │───▶│  Input          │───▶│  API Request    │───▶│  Trello         │
│  (CLI Args)     │    │  Processing     │    │  Generation     │    │  Response       │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
       │                        │                        │                        │
       │                        │                        │                        │
       ▼                        ▼                        ▼                        ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Output         │    │  Response       │    │  Data           │    │  JSON           │
│  Formatting     │    │  Processing     │    │  Transformation │    │  Parsing        │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
```

### 11. **Error Handling Flow**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Error Source   │───▶│  Error          │───▶│  Error          │───▶│  User           │
│  (Various)      │    │  Detection      │    │  Processing     │    │  Notification   │
└─────────────────┘    └─────────────────┘    └─────────────────┘    └─────────────────┘
                                     │                        │
                                     │                        │
                                     ▼                        ▼
                            ┌─────────────────┐    ┌─────────────────┐
                            │  Error          │    │  Recovery       │
                            │  Categorization │    │  Strategies     │
                            └─────────────────┘    └─────────────────┘
```

## Configuration Management

### 12. **Configuration Architecture**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                         Configuration Management                                 │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                     Environment Configuration                              │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  .env File      │  │  Environment    │  │  Default Values │         │   │
│  │  │  Management     │  │  Variables      │  │  Fallback       │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        Runtime Configuration                            │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Parameter      │  │  Argument       │  │  Dynamic        │         │   │
│  │  │  Validation     │  │  Processing     │  │  Defaults       │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## File Structure Architecture

### 13. **Project File Organization**

```
trello_sdk_test/
├── scripts/
│   ├── trello_manager.sh         # Main CLI application
│   ├── trello_card_parser.py     # Python output formatter
│   └── test_trello_manager.sh    # Shell test suite
├── tests/
│   ├── test_card_reading.py     # Python unit tests
│   ├── test_card_reading.feature # BDD test scenarios
│   └── TEST_SUMMARY.md          # Test results summary
├── docs/
│   ├── README.md                 # Documentation overview
│   ├── quick_start.md           # Getting started guide
│   └── progress.md               # Development progress
├── .env                          # Environment configuration
├── .gitignore                    # Git ignore rules
└── TODO.md                      # Task tracking
```

## Integration Points

### 14. **External System Integration**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                          External Integration Points                             │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                           Trello REST API                                 │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Authentication │  │  Rate Limiting  │  │  Error Handling │         │   │
│  │  │  & Authorization│  │  & Quotas       │  │  & Recovery     │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        Python Ecosystem                                 │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  json.tool      │  │  sys.stdin      │  │  Environment    │         │   │
│  │  │  Formatter      │  │  Processing     │  │  Variables      │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        System Dependencies                              │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  bash/sh        │  │  curl           │  │  jq (optional)  │         │   │
│  │  │  Interpreter    │  │  HTTP Client    │  │  JSON Processor  │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## Performance Considerations

### 15. **Performance Optimization Architecture**

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                         Performance Optimization                                │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        Request Optimization                             │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Field          │  │  Selective      │  │  HTTP Method    │         │   │
│  │  │  Selection      │  │  Loading        │  │  Optimization   │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        Response Processing                              │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Streaming      │  │  Incremental    │  │  Caching        │         │   │
│  │  │  Processing     │  │  Processing     │  │  Strategies      │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                     │                                            │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                         Error Resilience                                 │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │   │
│  │  │  Retry Logic    │  │  Fallback       │  │  Graceful       │         │   │
│  │  │  & Backoff      │  │  Mechanisms     │  │  Degradation    │         │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘         │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

These visual schemas provide a comprehensive architectural overview of the Trello Manager system, showing how different components interact, data flows through the system, and the overall structure of the application. Each diagram focuses on a specific aspect of the architecture, from high-level system design to detailed implementation patterns.

---

*I've been working on these diagrams while sipping my coffee, and Mr. Whiskers has been supervising from his perch on the bookshelf. Even he appreciates a good system diagram!*