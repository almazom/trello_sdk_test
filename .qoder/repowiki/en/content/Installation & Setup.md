# Installation & Setup

<cite>
**Referenced Files in This Document**   
- [trello_manager.sh](file://scripts/trello_manager.sh)
- [trello_card_parser.py](file://scripts/trello_card_parser.py)
- [.env](file://.env)
</cite>

## Prerequisites

Before installing and configuring the Trello CLI tool, ensure your system meets the following prerequisites:

- **Bash**: The tool is a bash script and requires a bash-compatible shell environment (version 4.0 or higher recommended)
- **curl**: Required for making HTTP requests to the Trello API
- **Python 3**: Needed for JSON processing and response formatting
- **json.tool module**: Python's built-in JSON formatting module, used for pretty-printing API responses

Verify these dependencies are installed by running the following commands in your terminal:

```bash
bash --version
curl --version
python3 --version
python3 -c "import json" && echo "json.tool available"
```

All commands should execute successfully without errors. If any component is missing, install it using your system's package manager (e.g., apt, brew, yum).

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L5)

## Repository Setup

The Trello CLI tool is distributed as a standalone bash script that can be easily integrated into your workflow. Follow these steps to set up the repository:

1. **Clone the repository** to your local machine:
```bash
git clone https://github.com/your-organization/trello_sdk_test.git
cd trello_sdk_test
```

2. **Navigate to the scripts directory** where the main executable resides:
```bash
cd scripts
```

3. **Verify the script permissions** to ensure it's executable:
```bash
chmod +x trello_manager.sh
```

The primary script `trello_manager.sh` serves as the command-line interface to interact with the Trello API, while `trello_card_parser.py` provides additional formatting capabilities for card data.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L1-L10)
- [trello_card_parser.py](file://scripts/trello_card_parser.py#L1-L5)

## Environment Configuration

The Trello CLI tool uses environment variables to store authentication credentials and default settings. Create a `.env` file in the project root directory to configure these variables.

### Creating the .env File

1. **Navigate to the project root directory** (one level above the scripts folder):
```bash
cd ..
```

2. **Create a new .env file** using your preferred text editor:
```bash
touch .env
```

3. **Add the required environment variables** to the `.env` file:

```env
TRELLO_API_KEY=your_api_key_here
TRELLO_TOKEN=your_token_here
TRELLO_DEFAULT_BOARD=your_default_board_id_here
```

### Environment Variables Reference

| Variable | Purpose | Required | Default |
|--------|---------|---------|---------|
| `TRELLO_API_KEY` | Your Trello API key for authentication | Yes | None |
| `TRELLO_TOKEN` | Your Trello token for API access | Yes | None |
| `TRELLO_DEFAULT_BOARD` | Default board ID for commands that operate on boards | No | Must be specified per command |

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L13-L15)

## Obtaining Trello API Credentials

To use the Trello CLI tool, you must obtain API credentials from the Trello developer portal:

1. **Visit the Trello Developer API page** at [https://developer.atlassian.com/cloud/trello/guides/get-started/](https://developer.atlassian.com/cloud/trello/guides/get-started/)

2. **Generate your API key**:
   - Click on "Get Started" or "API Key" section
   - Your API key will be displayed on the screen
   - Copy this key and save it securely

3. **Generate your token**:
   - Click the "Token" link next to your API key
   - You'll be prompted to allow access to your Trello account
   - Click "Allow" to generate your token
   - Copy the generated token

4. **Set appropriate permissions**:
   - The token should have "read" and "write" permissions for boards you intend to modify
   - Consider creating separate tokens for different environments (development, production)

5. **Store credentials securely** in your `.env` file, never commit them to version control.

The script automatically loads these credentials from the `.env` file when executed, using the `source` command to import the environment variables into the current shell session.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L8-L10)

## Verification and Testing

After completing the setup, verify that the Trello CLI tool is properly configured and functional:

1. **Test the help command** to verify the script is executable:
```bash
./trello_manager.sh help
```

This should display the complete usage documentation with all available commands.

2. **List your Trello boards** to verify authentication is working:
```bash
./trello_manager.sh list-boards
```

A successful response will return a JSON array of your accessible boards with their names and URLs.

3. **Verify environment loading** by checking if credentials are properly sourced:
```bash
echo "API Key: ${TRELLO_API_KEY:0:5}..."  # Should show first 5 characters of your key
```

If the environment variables are properly loaded, this command will display the beginning of your API key.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L110-L115)
- [trello_manager.sh](file://scripts/trello_manager.sh#L160-L165)

## Troubleshooting Common Issues

### Permission Errors
If you encounter "Permission denied" errors when running the script:
- Ensure the script has execute permissions: `chmod +x trello_manager.sh`
- Verify you're running the script from the correct directory
- Check that your user account has read/write access to the script and `.env` file

### Missing Dependencies
If the script fails with "command not found" errors:
- Verify curl is installed: `which curl`
- Confirm Python 3 is available: `which python3`
- Test json.tool functionality: `echo '{}' | python3 -m json.tool`

### Authentication Failures
If you receive authentication errors:
- Double-check your API key and token in the `.env` file
- Ensure there are no leading/trailing spaces in the credentials
- Verify the token has appropriate permissions on your Trello account
- Test credentials directly with the Trello API: `curl "https://api.trello.com/1/members/me?key=YOUR_KEY&token=YOUR_TOKEN"`

### Connection Issues
For network-related problems:
- Verify internet connectivity
- Check if any firewall or proxy is blocking API requests
- Ensure the Trello API endpoint is accessible: `https://api.trello.com`

The script includes built-in validation that checks for required credentials before executing any API calls, providing clear error messages when configuration issues are detected.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L95-L97)
- [trello_manager.sh](file://scripts/trello_manager.sh#L140-L150)

## Security Best Practices

When handling Trello API credentials, follow these security best practices:

1. **Never commit credentials to version control**:
   - Add `.env` to your `.gitignore` file
   - Use environment variables in production environments
   - Consider using secret management tools for team projects

2. **Use least privilege principle**:
   - Create tokens with only the permissions needed
   - Avoid using tokens with "account" or "billing" permissions unless absolutely necessary
   - Regularly review and rotate tokens

3. **Protect credential storage**:
   - Set appropriate file permissions: `chmod 600 .env`
   - Store the `.env` file outside web-accessible directories
   - Encrypt sensitive files when stored on shared systems

4. **Monitor API usage**:
   - Regularly review Trello's API usage logs
   - Set up alerts for unusual activity
   - Revoke tokens immediately if a security breach is suspected

The script is designed with security in mind, sourcing credentials from a local file rather than accepting them as command-line arguments, which could be visible in process lists or shell history.

**Section sources**
- [trello_manager.sh](file://scripts/trello_manager.sh#L8-L10)