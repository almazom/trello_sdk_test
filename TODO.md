# Trello Manager TDD Plan

- [ ] **Phase 1: Setup the Test Environment**
    - [x] 1.1. Create the test runner script `scripts/test_trello_manager.sh`.
    - [x] 1.2. In the test runner, implement helper functions for making assertions and printing test results.
    - [x] 1.3. In `trello_manager.sh`, add a `create-list <name>` command.
    - [x] 1.4. In the test runner, implement a `setup` function that ensures a list named `gemini-testing` exists, creating it if necessary. This list will be our testing sandbox.

- [ ] **Phase 2: Test and Implement CRUD**
    - [x] 2.1. **Create:** Write a test for `create-card` and verify it works.
    - [x] 2.2. **Read:** Write a test for the `read` command and verify it works.
    - [ ] 2.3. **Update (TDD):**
        - [x] 2.3.1. Write a failing test for a new `update-card <card_id> --name <new_name> --desc <new_desc>` command.
        - [x] 2.3.2. Implement the `update-card` command in `trello_manager.sh`.
        - [x] 2.3.3. Run the test again to ensure it passes.
    - [ ] 2.4. **Delete (TDD):**
        - [x] 2.4.1. Write a test for the existing `archive-card` command.

- [ ] **Phase 3: Cleanup**
    - [x] 3.1. Implement a `teardown` function in the test runner that archives the `gemini-testing` list to clean up the board.
    - [x] 3.2. Update the test runner to call `setup` at the beginning and `teardown` at the end.
    - [ ] 3.3. Commit the entire test suite and all script changes to your repository.
