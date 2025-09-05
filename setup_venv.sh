#!/bin/bash

# Setup script for ROS2 unbag virtual environment
# This script creates a Python virtual environment in the repository directory

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_NAME="ros2_unbag_venv"
VENV_PATH="${SCRIPT_DIR}/${VENV_NAME}"

echo "Repository directory: ${SCRIPT_DIR}"
echo "Virtual environment path: ${VENV_PATH}"

# Initialize and update git submodules
echo "Initializing and updating git submodules..."
cd "${SCRIPT_DIR}"
if git submodule update --init --recursive 2>/dev/null; then
    echo "Git submodules updated successfully."
else
    echo "Warning: Failed to update git submodules. This might be expected if not in a proper git repository."
    echo "Continuing with setup..."
fi

# Check if virtual environment already exists
if [ -d "${VENV_PATH}" ]; then
    echo "Virtual environment '${VENV_NAME}' already exists at: ${VENV_PATH}"
    echo "Updating existing virtual environment..."

    # Activate existing virtual environment
    source "${VENV_PATH}/bin/activate"

    # Upgrade pip
    echo "Upgrading pip..."
    pip install --upgrade pip

    # Install/upgrade ros2-unbag from local directory
    echo "Installing/upgrading ros2-unbag from local directory..."
    # Set a fallback version for setuptools-scm since git repository structure might be incomplete
    export SETUPTOOLS_SCM_PRETEND_VERSION_FOR_ROS2_UNBAG="1.0.0.dev0"
    pip install --upgrade "${SCRIPT_DIR}/ros2_unbag"

    deactivate

    echo ""
    echo "Virtual environment updated successfully!"
    echo ""
    echo "To activate the virtual environment with ROS support, run:"
    echo "source ./activate.sh"
    echo ""
    echo "To activate only the virtual environment (no ROS), run:"
    echo "source ${VENV_PATH}/bin/activate"
    echo ""
    echo "To deactivate when you're done, run:"
    echo "deactivate"
    return 0 2>/dev/null || exit 0
fi

# Check if Python 3 is available
if ! command -v python3 &> /dev/null; then
    echo "Error: Python 3 is not installed or not in PATH"
    return 1 2>/dev/null || exit 1
fi

# Create virtual environment
echo "Creating virtual environment '${VENV_NAME}'..."
python3 -m venv --system-site-packages "${VENV_PATH}"

# Check if virtual environment was created successfully
if [ $? -eq 0 ]; then
    echo "Virtual environment created successfully!"

    # Activate the new virtual environment
    source "${VENV_PATH}/bin/activate"

    # Upgrade pip
    echo "Upgrading pip..."
    pip install --upgrade pip

    # Install ros2-unbag from local directory
    echo "Installing ros2-unbag from local directory..."
    # Set a fallback version for setuptools-scm since git repository structure might be incomplete
    export SETUPTOOLS_SCM_PRETEND_VERSION_FOR_ROS2_UNBAG="1.0.0.dev0"
    pip install "${SCRIPT_DIR}/ros2_unbag"

    # Deactivate virtual environment
    deactivate

    echo ""
    echo "Virtual environment setup complete with ros2-unbag installed!"
    echo ""
    echo "To activate the virtual environment with ROS support, run:"
    echo "source ./activate.sh"
    echo ""
    echo "To activate only the virtual environment (no ROS), run:"
    echo "source ${VENV_PATH}/bin/activate"
    echo ""
    echo "To deactivate when you're done, run:"
    echo "deactivate"
else
    echo "Error: Failed to create virtual environment"
    return 1 2>/dev/null || exit 1
fi
