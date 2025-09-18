#!/bin/bash
# Dependency installation script for Trello Manager CLI

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Detect OS
OS="$(uname -s)"
case "${OS}" in
    Linux*)     MACHINE=Linux;;
    Darwin*)    MACHINE=Mac;;
    CYGWIN*)    MACHINE=Cygwin;;
    MINGW*)     MACHINE=MinGw;;
    MSYS_NT*)   MACHINE=Git;;
    *)          MACHINE="UNKNOWN:${OS}"
esac

print_status "Detected OS: ${MACHINE}"

# Install dependencies based on OS
if [[ "${MACHINE}" == "Mac" ]]; then
    # Check for Homebrew
    if ! command -v brew >/dev/null 2>&1; then
        print_error "Homebrew is required. Please install from https://brew.sh"
        exit 1
    fi

    print_status "Installing dependencies with Homebrew..."

    # Install or update dependencies
    brew install jq curl shellcheck shfmt yamllint bash || true

    # Install pre-commit if not present
    if ! command -v pre-commit >/dev/null 2>&1; then
        brew install pre-commit
    fi

elif [[ "${MACHINE}" == "Linux" ]]; then
    # Check for package manager
    if command -v apt-get >/dev/null 2>&1; then
        print_status "Installing dependencies with apt-get..."
        sudo apt-get update
        sudo apt-get install -y jq curl shellcheck yamllint bash
    elif command -v yum >/dev/null 2>&1; then
        print_status "Installing dependencies with yum..."
        sudo yum install -y epel-release
        sudo yum install -y jq curl ShellCheck yamllint bash
    elif command -v pacman >/dev/null 2>&1; then
        print_status "Installing dependencies with pacman..."
        sudo pacman -Syu --noconfirm
        sudo pacman -S --noconfirm jq curl shellcheck yamllint bash
    else
        print_error "No supported package manager found"
        exit 1
    fi

    # Install shfmt
    if ! command -v shfmt >/dev/null 2>&1; then
        print_status "Installing shfmt..."
        curl -sS https://webi.sh/shfmt | sh
    fi

    # Install pre-commit
    if ! command -v pre-commit >/dev/null 2>&1; then
        if command -v pip3 >/dev/null 2>&1; then
            pip3 install pre-commit
        else
            print_warning "pip3 not found. Skipping pre-commit installation."
        fi
    fi
else
    print_error "Unsupported operating system: ${MACHINE}"
    exit 1
fi

# Verify installations
print_status "Verifying installations..."

DEPENDENCIES=("jq" "curl" "bash")
for dep in "${DEPENDENCIES[@]}"; do
    if command -v "${dep}" >/dev/null 2>&1; then
        print_status "✓ ${dep} installed"
    else
        print_error "✗ ${dep} not found"
    fi
done

# Optional dependencies
OPTIONAL_DEPS=("shellcheck" "shfmt" "yamllint" "pre-commit")
for dep in "${OPTIONAL_DEPS[@]}"; do
    if command -v "${dep}" >/dev/null 2>&1; then
        print_status "✓ ${dep} installed (optional)"
    else
        print_warning "! ${dep} not found (optional)"
    fi
done

# Set up pre-commit hooks if .git directory exists
if [[ -d ".git" ]] && command -v pre-commit >/dev/null 2>&1; then
    print_status "Setting up pre-commit hooks..."
    pre-commit install
    pre-commit install --hook-type commit-msg
fi

print_status "Dependency installation complete!"
print_status "You can now run: ./scripts/trello_manager.sh --help"
