#!/bin/bash
# Simple test script for checklist functionality

set -euo pipefail

source .env

API_BASE="https://api.trello.com/1"

echo "Creating test card..."
LIST_RESPONSE=$(curl -s -X POST "$API_BASE/lists?name=Test%20List& idBoard=$TRELLO_DEFAULT_BOARD& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN")
LIST_ID=$(echo "$LIST_RESPONSE" | jq -r '.id')

CARD_RESPONSE=$(curl -s -X POST "$API_BASE/cards?name=Test%20Card& idList=$LIST_ID& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN")
CARD_ID=$(echo "$CARD_RESPONSE" | jq -r '.id')

echo "Created card: $CARD_ID"

echo "Creating checklist..."
CHECKLIST_RESPONSE=$(curl -s -X POST "$API_BASE/checklists?name=Test%20Checklist& idCard=$CARD_ID& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN")
CHECKLIST_ID=$(echo "$CHECKLIST_RESPONSE" | jq -r '.id')

echo "Created checklist: $CHECKLIST_ID"

echo "Adding items..."
ITEM1_RESPONSE=$(curl -s -X POST "$API_BASE/checklists/$CHECKLIST_ID/checkItems?name=Item%201& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN")
ITEM1_ID=$(echo "$ITEM1_RESPONSE" | jq -r '.id')

ITEM2_RESPONSE=$(curl -s -X POST "$API_BASE/checklists/$CHECKLIST_ID/checkItems?name=Item%202& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN")
ITEM2_ID=$(echo "$ITEM2_RESPONSE" | jq -r '.id')

echo "Testing item 1 completion..."
curl -s -X PUT "$API_BASE/cards/$CARD_ID/checkItem/$ITEM1_ID?state=complete& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN" > /dev/null
echo "Item 1 marked complete"

curl -s -X PUT "$API_BASE/cards/$CARD_ID/checkItem/$ITEM1_ID?state=incomplete& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN" > /dev/null
echo "Item 1 marked incomplete"

echo "Testing item 2 completion..."
curl -s -X PUT "$API_BASE/cards/$CARD_ID/checkItem/$ITEM2_ID?state=complete& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN" > /dev/null
echo "Item 2 marked complete"

echo "Final state:"
curl -s "$API_BASE/cards/$CARD_ID/checklists?key=$TRELLO_API_KEY&token=$TRELLO_TOKEN" | jq

echo "Cleaning up..."
curl -s -X PUT "$API_BASE/cards/$CARD_ID?closed=true& key=$TRELLO_API_KEY&token=$TRELLO_TOKEN" > /dev/null

echo "Test completed!"
