#!/bin/bash

# Get the directory where this script is located (repository root)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_NAME="ros2_unbag_venv"
VENV_PATH="${SCRIPT_DIR}/${VENV_NAME}"

ROS_DISTRO="humble"  # Change this to your ROS 2 distribution if needed

# Check if virtual environment exists
if [ ! -d "${VENV_PATH}" ]; then
    echo "Error: Virtual environment '${VENV_NAME}' not found at: ${VENV_PATH}"
    echo "Please run ./setup_venv.sh first to create the virtual environment."
    return 1 2>/dev/null || exit 1
fi

# Activate the virtual environment
echo "Activating virtual environment..."
source "${VENV_PATH}/bin/activate"

# Source ROS 2
echo "Sourcing ROS 2..."
source /opt/ros/${ROS_DISTRO}/setup.bash

# Set PYTHONPATH to include ROS 2 and the virtual environment
export PYTHONPATH="/opt/ros/${ROS_DISTRO}/lib/python3.10/site-packages:/opt/ros/${ROS_DISTRO}/local/lib/python3.10/dist-packages:$VIRTUAL_ENV/lib/python3.10/site-packages"

echo ""
echo "Virtual environment and ROS 2 activated successfully!"
echo "PYTHONPATH=$PYTHONPATH"
echo ""
echo "To deactivate, run: deactivate"
