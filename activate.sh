#!/bin/bash

# Get the directory where this script is located (repository root)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_NAME="ros2_unbag_venv"
VENV_PATH="${SCRIPT_DIR}/${VENV_NAME}"

# Detect ROS 2 distribution if not already set in the environment
if [ -z "${ROS_DISTRO:-}" ]; then
    if [ -f "/opt/ros/jazzy/setup.bash" ]; then
        ROS_DISTRO="jazzy"
    elif [ -f "/opt/ros/humble/setup.bash" ]; then
        ROS_DISTRO="humble"
    else
        echo "Error: Could not detect a ROS 2 installation under /opt/ros. Set ROS_DISTRO before sourcing activate.sh."
        return 1 2>/dev/null || exit 1
    fi
fi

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
echo "Sourcing ROS 2 (${ROS_DISTRO})..."
source "/opt/ros/${ROS_DISTRO}/setup.bash"

# Detect Python major.minor version dynamically (e.g. 3.10 on Humble, 3.12 on Jazzy)
PY_VER="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"

# Prepend ROS 2 and virtual environment site-packages to PYTHONPATH
NEW_PYTHONPATH="/opt/ros/${ROS_DISTRO}/lib/python${PY_VER}/site-packages"
if [ -d "/opt/ros/${ROS_DISTRO}/local/lib/python${PY_VER}/dist-packages" ]; then
    NEW_PYTHONPATH="${NEW_PYTHONPATH}:/opt/ros/${ROS_DISTRO}/local/lib/python${PY_VER}/dist-packages"
fi
NEW_PYTHONPATH="${NEW_PYTHONPATH}:${VIRTUAL_ENV}/lib/python${PY_VER}/site-packages"
if [ -n "${PYTHONPATH:-}" ]; then
    NEW_PYTHONPATH="${NEW_PYTHONPATH}:${PYTHONPATH}"
fi
export PYTHONPATH="${NEW_PYTHONPATH}"

echo ""
echo "Virtual environment and ROS 2 (${ROS_DISTRO}) activated successfully!"
echo "PYTHONPATH=${PYTHONPATH}"
echo ""
echo "To deactivate, run: deactivate"
