#!/usr/bin/env python3
"""
Comprehensive test suite for Trello card reading functionality.
Tests both basic card reading and detailed card information retrieval.
"""

import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Dict, List, Any

import pytest


class TestCardReading:
    """Test class for Trello card reading functionality."""

    @pytest.fixture(autouse=True)
    def setup(self):
        """Setup test environment."""
        self.script_dir = Path(__file__).parent.parent / "scripts"
        self.trello_manager = self.script_dir / "trello_manager.sh"
        self.test_card_id = "ZpTWAoTn"
        self.test_card_url = f"https://trello.com/c/{self.test_card_id}/test-card"

    def run_command(self, *args: str) -> tuple[int, str, str]:
        """Run a command and return exit code, stdout, stderr."""
        cmd = [str(self.trello_manager)] + list(args)
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            cwd=self.script_dir.parent
        )
        return result.returncode, result.stdout, result.stderr

    def test_read_card_basic(self):
        """Test basic card reading functionality."""
        # Test with card ID
        exit_code, stdout, stderr = self.run_command("read", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Check required elements are present
        assert len(stdout.strip()) > 0, "Output should not be empty"

        # The output should be formatted by trello_card_parser.py
        # It should contain a name line followed by dashes
        lines = stdout.strip().split('\n')
        assert len(lines) >= 3, "Output should have at least 3 lines"

        # First line is name
        name = lines[0]
        assert len(name) > 0, "Card name should not be empty"

        # Second line should be dashes of same length
        dashes = lines[1]
        assert dashes == '-' * len(name), "Second line should be dashes matching name length"

        # Should have description or [No description]
        desc_line = lines[2]
        assert desc_line != "", "Should have description line"

        # Should have URL
        assert "Link:" in stdout, "Output should contain card URL"

    def test_read_card_with_url(self):
        """Test reading card using full URL."""
        exit_code, stdout, stderr = self.run_command("read", self.test_card_url)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"
        assert len(stdout.strip()) > 0, "Output should not be empty"

        # Output should be same as using just ID
        lines = stdout.strip().split('\n')
        assert len(lines) >= 3, "Output should have at least 3 lines"

    def test_read_card_invalid_id(self):
        """Test error handling for invalid card ID."""
        exit_code, stdout, stderr = self.run_command("read", "INVALID123")

        # Should fail with non-zero exit code
        assert exit_code != 0, "Command should fail with invalid card ID"

    def test_details_basic(self):
        """Test basic details command without --full flag."""
        exit_code, stdout, stderr = self.run_command("details", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Output should be JSON
        try:
            data = json.loads(stdout)
        except json.JSONDecodeError:
            # If not JSON, check if it's the basic format
            assert "name" in stdout or "desc" in stdout, "Output should contain card info"
            return

        # If JSON, check required fields
        assert "name" in data, "JSON should contain name field"
        assert "desc" in data, "JSON should contain desc field"
        assert "shortUrl" in data, "JSON should contain shortUrl field"

    def test_details_full_with_sections(self):
        """Test full details command with all sections."""
        exit_code, stdout, stderr = self.run_command("details", "--full", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Check for section headers
        assert "=== CARD DETAILS ===" in stdout, "Should have CARD DETAILS section"
        assert "=== CHECKLISTS ===" in stdout, "Should have CHECKLISTS section"
        assert "=== COMMENTS AND ACTIONS ===" in stdout, "Should have COMMENTS AND ACTIONS section"

        # Parse each section
        sections = stdout.split("\n\n")
        card_details = None
        checklists = None
        comments = None

        for section in sections:
            if "=== CARD DETAILS ===" in section:
                card_details = section.split("=== CARD DETAILS ===")[1].strip()
            elif "=== CHECKLISTS ===" in section:
                checklists = section.split("=== CHECKLISTS ===")[1].strip()
            elif "=== COMMENTS AND ACTIONS ===" in section:
                comments = section.split("=== COMMENTS AND ACTIONS ===")[1].strip()

        # Verify card details section
        assert card_details is not None, "Card details section should exist"
        try:
            card_data = json.loads(card_details)
            assert "name" in card_data, "Card details should include name"
            assert "desc" in card_data, "Card details should include description"
            assert "shortUrl" in card_data, "Card details should include URL"
            assert "idList" in card_data, "Card details should include list ID"
            assert "idBoard" in card_data, "Card details should include board ID"
            assert "closed" in card_data, "Card details should include closed status"
        except json.JSONDecodeError:
            pytest.fail("Card details should be valid JSON")

        # Verify checklists section
        assert checklists is not None, "Checklists section should exist"
        try:
            checklists_data = json.loads(checklists)
            assert isinstance(checklists_data, list), "Checklists should be an array"

            # If checklists exist, verify their structure
            for checklist in checklists_data:
                assert "name" in checklist, "Checklist should have name"
                assert "checkItems" in checklist, "Checklist should have items"
                assert isinstance(checklist["checkItems"], list), "CheckItems should be an array"

                # Verify checklist items
                for item in checklist["checkItems"]:
                    assert "name" in item, "Checklist item should have name"
                    assert "state" in item, "Checklist item should have state (complete/incomplete)"
                    assert item["state"] in ["complete", "incomplete"], "State should be 'complete' or 'incomplete'"
        except json.JSONDecodeError:
            pytest.fail("Checklists should be valid JSON")

        # Verify comments section
        assert comments is not None, "Comments section should exist"
        try:
            comments_data = json.loads(comments)
            assert isinstance(comments_data, list), "Comments should be an array"

            # If comments exist, verify their structure
            for comment in comments_data:
                assert "type" in comment, "Action should have type"
                assert "date" in comment, "Action should have date"

                if comment["type"] == "commentCard":
                    assert "data" in comment, "Comment should have data"
                    assert "text" in comment["data"], "Comment should have text"
                    assert "memberCreator" in comment, "Comment should have creator"
                    assert "fullName" in comment["memberCreator"], "Creator should have fullName"
                    assert "username" in comment["memberCreator"], "Creator should have username"
        except json.JSONDecodeError:
            pytest.fail("Comments should be valid JSON")

    def test_card_with_labels(self):
        """Test that card details include labels when present."""
        exit_code, stdout, stderr = self.run_command("details", "--full", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Extract card details section
        card_section = stdout.split("=== CARD DETAILS ===")[1].split("=== CHECKLISTS ===")[0].strip()

        try:
            card_data = json.loads(card_section)

            # Check if labels field exists
            if "labels" in card_data:
                labels = card_data["labels"]
                assert isinstance(labels, list), "Labels should be an array"

                for label in labels:
                    assert "name" in label, "Label should have name"
                    assert "color" in label, "Label should have color"
        except json.JSONDecodeError:
            pytest.fail("Card details should be valid JSON")

    def test_card_with_attachments(self):
        """Test that card details include attachments when present."""
        exit_code, stdout, stderr = self.run_command("details", "--full", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Extract card details section
        card_section = stdout.split("=== CARD DETAILS ===")[1].split("=== CHECKLISTS ===")[0].strip()

        try:
            card_data = json.loads(card_section)

            # Check if attachments field exists
            if "attachments" in card_data:
                attachments = card_data["attachments"]
                assert isinstance(attachments, list), "Attachments should be an array"

                for attachment in attachments:
                    assert "name" in attachment, "Attachment should have name"
                    assert "url" in attachment, "Attachment should have URL"
                    assert "date" in attachment, "Attachment should have date"
                    assert "mimeType" in attachment, "Attachment should have mimeType"
        except json.JSONDecodeError:
            pytest.fail("Card details should be valid JSON")

    def test_output_format_readability(self):
        """Test that the output is readable and properly formatted."""
        # Test basic read format
        exit_code, stdout, stderr = self.run_command("read", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Check that there are proper line breaks
        lines = stdout.split('\n')
        assert len(lines) >= 3, "Should have multiple lines"

        # Check that empty lines separate sections
        if len(lines) > 4:
            # There should be an empty line between description and URL
            # lines[-3] is empty, lines[-2] is URL, lines[-1] is empty (trailing)
            assert lines[-3].strip() == "" and lines[-2].startswith("Link:"), \
                "Should have empty line before URL"

        # Test full details format
        exit_code, stdout, stderr = self.run_command("details", "--full", self.test_card_id)

        assert exit_code == 0, f"Command failed with stderr: {stderr}"

        # Check section separators
        assert "\n\n" in stdout, "Sections should be separated by empty lines"

        # Check JSON formatting (should be pretty-printed)
        json_sections = [
            stdout.split("=== CARD DETAILS ===")[1].split("=== CHECKLISTS ===")[0].strip(),
            stdout.split("=== CHECKLISTS ===")[1].split("=== COMMENTS AND ACTIONS ===")[0].strip(),
            stdout.split("=== COMMENTS AND ACTIONS ===")[1].strip()
        ]

        for section in json_sections:
            if section:
                # Should be valid JSON
                try:
                    json.loads(section)
                except json.JSONDecodeError:
                    pytest.fail(f"Section should be valid JSON: {section[:100]}...")


if __name__ == "__main__":
    # Run tests with pytest
    pytest.main([__file__, "-v"])