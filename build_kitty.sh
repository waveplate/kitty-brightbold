#!/usr/bin/env bash
# Script to clone/update Kitty, apply the bold_is_bright patch, build, and copy executables.
set -euo pipefail

# Ensure we are in the script's directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

# --- CONFIGURATION ---
# You can change the directory name where Kitty is cloned below
CLONE_DIR="kitty-src"
# ---------------------

PATCH_FILE="${SCRIPT_DIR}/bold_is_bright.patch"
VERSION_TAG="v0.47.0"
GET_LATEST=false

# Parse command line arguments
for arg in "$@"; do
    case "$arg" in
        --latest|-l)
            GET_LATEST=true
            ;;
        *)
            echo "Unknown argument: $arg"
            echo "Usage: $0 [--latest|-l]"
            exit 1
            ;;
    esac
done

echo "=== Syncing Kitty Source ==="
if [ ! -d "${CLONE_DIR}" ]; then
    echo "Cloning https://github.com/kovidgoyal/kitty into ${CLONE_DIR}..."
    git clone https://github.com/kovidgoyal/kitty "${CLONE_DIR}"
fi

cd "${CLONE_DIR}"

# Fetch updates
echo "Fetching latest tags and branches from origin..."
git fetch origin --tags

if [ "${GET_LATEST}" = true ]; then
    echo "Checking out the latest upstream master branch..."
    git checkout master
    git reset --hard origin/master
else
    echo "Checking out tag ${VERSION_TAG}..."
    git checkout "${VERSION_TAG}"
    git reset --hard "${VERSION_TAG}"
fi

# Clean the workspace to ensure a clean state
echo "Cleaning the workspace in ${CLONE_DIR}..."
git clean -fdx

# Apply the bold_is_bright patch
echo "=== Applying bold_is_bright patch ==="
if git apply --verbose "${PATCH_FILE}"; then
    echo "Patch applied successfully!"
else
    echo "ERROR: Failed to apply patch cleanly."
    exit 1
fi

# Perform the build
echo "=== Performing the Build ==="
if ./dev.sh build; then
    echo "Build completed successfully!"
else
    echo "ERROR: Build failed."
    exit 1
fi

# Copy the built executables to the script's directory
echo "=== Copying Executables ==="
LAUNCHER_DIR="kitty/launcher"
if [ -f "${LAUNCHER_DIR}/kitty" ] && [ -f "${LAUNCHER_DIR}/kitten" ]; then
    # Handle name collision if CLONE_DIR is named 'kitty'
    if [ -d "${SCRIPT_DIR}/kitty" ]; then
        echo "WARNING: A directory named '${SCRIPT_DIR}/kitty' already exists (likely the clone directory)."
        echo "Copying 'kitty' executable as '${SCRIPT_DIR}/kitty-bin' instead to avoid name collision..."
        cp "${LAUNCHER_DIR}/kitty" "${SCRIPT_DIR}/kitty-bin"
        cp "${LAUNCHER_DIR}/kitten" "${SCRIPT_DIR}/kitten"
        echo "Copied successfully to:"
        echo "  ${SCRIPT_DIR}/kitty-bin"
        echo "  ${SCRIPT_DIR}/kitten"
    else
        echo "Copying kitty and kitten executables from ${CLONE_DIR}/${LAUNCHER_DIR} to ${SCRIPT_DIR}..."
        cp "${LAUNCHER_DIR}/kitty" "${SCRIPT_DIR}/"
        cp "${LAUNCHER_DIR}/kitten" "${SCRIPT_DIR}/"
        echo "Copied successfully to:"
        echo "  ${SCRIPT_DIR}/kitty"
        echo "  ${SCRIPT_DIR}/kitten"
    fi
else
    echo "ERROR: Built executables not found in ${CLONE_DIR}/${LAUNCHER_DIR}"
    exit 1
fi

echo ""
echo "=========================================================="
echo " Setup & Build Complete!"
echo "=========================================================="
echo "Kitty has been built successfully and the executables have"
echo "been copied to your patch directory:"
if [ -d "${SCRIPT_DIR}/kitty" ]; then
    echo "  ${SCRIPT_DIR}/kitty-bin"
else
    echo "  ${SCRIPT_DIR}/kitty"
fi
echo "  ${SCRIPT_DIR}/kitten"
echo ""
echo "IMPORTANT:"
echo "You must add the following option to your Kitty configuration"
echo "file (usually ~/.config/kitty/kitty.conf):"
echo ""
echo "  bold_is_bright true"
echo "=========================================================="
echo ""
