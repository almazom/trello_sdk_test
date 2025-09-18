# Trello Manager CLI - Quick Reference

## Installation

```bash
# Clone the repository
git clone <repository-url>
cd trello_sdk_test

# Set up environment
cp .env.example .env
# Edit .env with your Trello credentials

# Make executable
chmod +x scripts/trello_manager.sh

# Test installation
./scripts/trello_manager.sh --help
```

## Configuration

### Environment Variables

```bash
# Required
TRELLO_API_KEY=your_api_key
TRELLO_TOKEN=your_access_token

# Optional
TRELLO_DEFAULT_BOARD=your_board_id
TRELLO_FORMAT=json|yaml|pretty
TRELLO_PROFILE=default|development|staging|production
```

### Profile-based Configuration

```bash
# Create environment-specific configs
.env.development  # Dev environment
.env.staging      # Staging environment
.env.production   # Production environment

# Use profile
TRELLO_PROFILE=staging ./scripts/trello_manager.sh read <card-id>
```

## Common Commands

### Card Operations

```bash
# Read card (all info by default)
./scripts/trello_manager.sh read <card-id>
./scripts/trello_manager.sh read <card-id> --all
./scripts/trello_manager.sh read https://trello.com/c/<short-id>

# Create card
./scripts/trello_manager.sh create "Card Name" --list "List Name" --desc "Description"

# List cards
./scripts/trello_manager.sh list
./scripts/trello_manager.sh list --list "List Name"
./scripts/trello_manager.sh list --board <board-id>

# Search cards
./scripts/trello_manager.sh search "query"
```

### Checklist Management

```bash
# Complete checklist item
./scripts/trello_manager.sh complete-checklist <card-id> "Item Name"
```

### Output Formats

```bash
# JSON output
TRELLO_FORMAT=json ./scripts/trello_manager.sh read <card-id>

# YAML output
TRELLO_FORMAT=yaml ./scripts/trello_manager.sh read <card-id>

# Pretty output (default)
TRELLO_FORMAT=pretty ./scripts/trello_manager.sh read <card-id>
```

## Advanced Usage

### API Operations

```bash
# Direct API calls
./scripts/trello_manager.sh api get "/cards/<id>"
./scripts/trello_manager.sh api post "/cards" --data '{"name":"New Card"}'
```

### Batch Operations

```bash
# Process multiple cards
./scripts/trello_manager.sh batch --file cards.txt
```

### Custom Commands

```bash
# Add custom command
echo 'command_custom() { echo "Custom command"; }' >> custom_commands.sh
```

## Error Handling

The tool provides detailed error messages:

```bash
# Common errors
ERROR: Invalid card ID format
ERROR: Trello API rate limit exceeded
ERROR: Configuration file not found
ERROR: Network connection failed
```

## Integration Examples

### Shell Scripts

```bash
#!/bin/bash
# Example: Create weekly summary card
source scripts/trello_manager.sh

create_summary_card() {
    local summary=$(generate_weekly_summary)
    ./scripts/trello_manager.sh create \
        "Weekly Summary $(date +%Y-%m-%d)" \
        --list "Done" \
        --desc "$summary"
}
```

### CI/CD Pipeline

```yaml
# GitHub Actions example
- name: Create Trello Card
  run: |
    echo "RELEASE_VERSION=${GITHUB_REF#refs/tags/}" >> $GITHUB_ENV
    ./scripts/trello_manager.sh create \
        "Release ${{ env.RELEASE_VERSION }}" \
        --list "Releases" \
        --desc "Automated release card"
  env:
    TRELLO_API_KEY: ${{ secrets.TRELLO_API_KEY }}
    TRELLO_TOKEN: ${{ secrets.TRELLO_TOKEN }}
```

### Python Integration

```python
import subprocess
import json

def get_card_info(card_id):
    result = subprocess.run([
        './scripts/trello_manager.sh',
        'read', card_id,
        '--format', 'json'
    ], capture_output=True, text=True)

    if result.returncode == 0:
        return json.loads(result.stdout)
    return None
```

## Troubleshooting

### Common Issues

1. **Permission Denied**
   ```bash
   chmod +x scripts/trello_manager.sh
   ```

2. **API Authentication Failed**
   ```bash
   # Verify credentials
   echo "API Key: $TRELLO_API_KEY"
   echo "Token: $TRELLO_TOKEN"
   ```

3. **jq Not Found**
   ```bash
   # macOS
   brew install jq

   # Ubuntu/Debian
   sudo apt-get install jq
   ```

4. **Rate Limiting**
   ```bash
   # Wait and retry
   sleep 30
   ./scripts/trello_manager.sh <command>
   ```

### Debug Mode

```bash
# Enable debug output
TRELLO_DEBUG=1 ./scripts/trello_manager.sh <command>

# Verbose API logging
TRELLO_VERBOSE=1 ./scripts/trello_manager.sh <command>
```

## Tips and Best Practices

1. **Use Profiles**: Separate environments with different .env files
2. **Script with JSON**: Use JSON output for programmatic access
3. **Error Handling**: Always check return codes in scripts
4. **Rate Limits**: Implement delays for batch operations
5. **Security**: Never commit .env files to version control

## Support

- Documentation: `docs/` directory
- Examples: `examples/` directory
- Issues: GitHub Issues
- Discussions: GitHub Discussions
