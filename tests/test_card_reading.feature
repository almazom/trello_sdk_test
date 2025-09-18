Feature: Trello Card Reading Functionality
  As a Trello user, I want to read card information through the CLI
  So that I can view card details, checklists, comments, and attachments

  Scenario: Basic card reading with --read_card command
    Given I have a valid card ID "ZpTWAoTn"
    When I run the command "trello_manager.sh read ZpTWAoTn"
    Then the output should display the card name
    And the output should display the card description (or "[No description]")
    And the output should display the card URL
    And the output should NOT include checklists
    And the output should NOT include comments
    And the output should NOT include attachments
    And the output should NOT include labels
    And the output should NOT include members

  Scenario: Detailed card reading with details command
    Given I have a valid card ID "ZpTWAoTn"
    When I run the command "trello_manager.sh details ZpTWAoTn"
    Then the output should display the card name
    And the output should display the card description
    And the output should display the card URL
    And the output should display basic metadata (idList, idBoard, closed)
    And the output should display member information
    And the output should NOT include checklists
    And the output should NOT include comments
    And the output should NOT include attachments in detail

  Scenario: Full card reading with details --full command
    Given I have a valid card ID "ZpTWAoTn"
    When I run the command "trello_manager.sh details --full ZpTWAoTn"
    Then the output should be divided into sections with "=== SECTION NAME ===" headers
    And the "CARD DETAILS" section should include all card fields
    And the "CHECKLISTS" section should display all checklists
    And each checklist should display all items with their checked state
    And the "COMMENTS AND ACTIONS" section should display all comments
    And each comment should include the creator's name and date
    And the "CARD DETAILS" section should include attachments if they exist
    And the "CARD DETAILS" section should include labels if they exist
    And the "CARD DETAILS" section should include all member details

  Scenario: Card with checklists should display all items
    Given I have a card with checklists
    When I run the command "trello_manager.sh details --full <card_id>"
    Then each checklist should show its name
    And each checklist item should show its name
    And each checklist item should show its completion state
    And the output should be formatted as valid JSON

  Scenario: Card with comments should display all comments
    Given I have a card with comments
    When I run the command "trello_manager.sh details --full <card_id>"
    Then the output should include all comments
    And each comment should show the creator's fullName
    And each comment should show the creator's username
    And the comment text should be properly displayed

  Scenario: Card with attachments should display attachment info
    Given I have a card with attachments
    When I run the command "trello_manager.sh details --full <card_id>"
    Then the output should include attachment details
    And each attachment should show its name
    And each attachment should show its URL
    And each attachment should show its date and mimeType

  Scenario: Card with labels should display label info
    Given I have a card with labels
    When I run the command "trello_manager.sh details --full <card_id>"
    Then the output should include label details
    And each label should show its name
    And each label should show its color

  Scenario: Error handling for invalid card ID
    Given I have an invalid card ID "INVALID123"
    When I run the command "trello_manager.sh read INVALID123"
    Then the command should exit with an error
    And the error message should be displayed

  Scenario: Card URL extraction from full URL
    Given I have a full Trello card URL "https://trello.com/c/ZpTWAoTn/some-card-name"
    When I run the command "trello_manager.sh read https://trello.com/c/ZpTWAoTn/some-card-name"
    Then the command should successfully read the card
    And the output should be the same as using just the ID "ZpTWAoTn"