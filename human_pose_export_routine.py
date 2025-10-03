"""
Custom export routines for HumanPose message type.
"""

import numpy as np
import json
import csv

from pathlib import Path

from ros2_unbag.core.routines.base import ExportRoutine, ExportMode, ExportMetadata


@ExportRoutine("rt_hmp_interfaces/msg/HumanPose", ["HumanPose/json"], mode=ExportMode.SINGLE_FILE)
def export_human_pose_json(msg, path: Path, fmt: str, metadata: ExportMetadata, bag_timestamp=None):
    """
    Export HumanPose messages to JSON format.
    All poses are saved to a single JSON file as separate objects.

    Args:
        msg: The ROS message to export.
        path: Output file path (without extension).
        fmt: Desired export format (e.g. "text/plain").
        metadata: Additional metadata (e.g. index, max index).
        bag_timestamp: Bag timestamp in nanoseconds.

    Returns:
        None
    """

    if fmt != "HumanPose/json":
        raise ValueError(f"Unsupported format: {fmt}")

    # Use persistent storage to accumulate data across calls
    ps = export_human_pose_numpy.persistent_storage

    if metadata.index == 0:
        ps["poses"] = {}

    timestamp = int(msg.header.stamp.sec * 1e9 + msg.header.stamp.nanosec)

    # Extract pose data from the message
    ps["poses"][timestamp] = {
        "timestamp": {"sec": msg.header.stamp.sec, "nanosec": msg.header.stamp.nanosec},
        "bag_timestamp": {"nanosec": bag_timestamp},
        "frame_id": msg.header.frame_id,
        "body_model_type": msg.body_model_type,
        "num_joints": msg.num_joints,
        "translation": [msg.trans.x, msg.trans.y, msg.trans.z],
        "rotations": list(msg.rots),
    }

    if metadata.index == metadata.max_index:
        with open(path.with_suffix(".json"), "w") as f:
            json.dump(ps["poses"], f)
            f.write("\n")


@ExportRoutine("rt_hmp_interfaces/msg/HumanPose", ["HumanPose/csv"], mode=ExportMode.SINGLE_FILE)
def export_human_pose_csv(msg, path: Path, fmt: str, metadata: ExportMetadata, bag_timestamp=None):
    """
    Export HumanPose messages to CSV format.
    All poses are saved to a single CSV file with flattened rotation data.

    Args:
        msg: The ROS message to export.
        path: Output file path (without extension).
        fmt: Desired export format (e.g. "text/plain").
        metadata: Additional metadata (e.g. index, max index).
        bag_timestamp: Bag timestamp in nanoseconds.

    Returns:
        None
    """

    if fmt != "HumanPose/csv":
        raise ValueError(f"Unsupported format: {fmt}")

    # Prepare CSV data
    timestamp = int(msg.header.stamp.sec* 1e9 + msg.header.stamp.nanosec)

    # Create row data - flatten rotations for CSV
    row_data = [timestamp, bag_timestamp, msg.header.frame_id, msg.body_model_type, msg.num_joints, msg.trans.x, msg.trans.y, msg.trans.z]

    # Add flattened rotations
    row_data.extend(list(msg.rots))

    # Write to CSV file
    with open(path.with_suffix(".csv"), "a", newline="") as f:
        writer = csv.writer(f)

        if metadata.index == 0:
            # Create header row
            headers = ["timestamp", "bag_timestamp", "frame_id", "body_model_type", "num_joints", "trans_x", "trans_y", "trans_z"]

            # Add rotation headers (assuming maximum common number of joints)
            max_rots = len(msg.rots)
            for i in range(0, max_rots, 3):
                joint_idx = i // 3
                headers.extend([f"joint_{joint_idx}_rot_x", f"joint_{joint_idx}_rot_y", f"joint_{joint_idx}_rot_z"])

            writer.writerow(headers)

        writer.writerow(row_data)


@ExportRoutine("rt_hmp_interfaces/msg/HumanPose", ["HumanPose/numpy"], mode=ExportMode.SINGLE_FILE)
def export_human_pose_numpy(msg, path: Path, fmt: str, metadata: ExportMetadata, bag_timestamp=None):
    """
    Export HumanPose messages to NumPy format (.npz file).
    Accumulates all pose data and writes a single compressed NumPy archive at the end.

    Args:
        msg: The ROS message to export.
        path: Output file path (without extension).
        fmt: Desired export format (e.g. "text/plain").
        metadata: Additional metadata (e.g. index, max index).
        bag_timestamp: Bag timestamp in nanoseconds.

    Returns:
        None
    """

    # Use persistent storage to accumulate data across calls
    ps = export_human_pose_numpy.persistent_storage

    # Initialize storage on first message
    if metadata.index == 0:
        ps["timestamps"] = []
        ps["bag_timestamps"] = []
        ps["frame_ids"] = []
        ps["body_model_types"] = []
        ps["num_joints"] = []
        ps["translations"] = []
        ps["rotations"] = []

    # Add current message data
    ps["timestamps"].append({"sec": msg.header.stamp.sec, "nanosec": msg.header.stamp.nanosec})
    ps["bag_timestamps"].append(bag_timestamp)
    ps["frame_ids"].append(msg.header.frame_id)
    ps["body_model_types"].append(msg.body_model_type)
    ps["num_joints"].append(msg.num_joints)
    ps["translations"].append(np.array([msg.trans.x, msg.trans.y, msg.trans.z]))
    ps["rotations"].append(np.array(msg.rots).reshape(-1, 3))

    # On last message, save final file
    if metadata.index == metadata.max_index:
        poses_dict = {}
        for idx in range(len(ps["timestamps"])):
            timestamp_key = int(ps["timestamps"][idx]["sec"] * 1e9 + ps["timestamps"][idx]["nanosec"])
            poses_dict[timestamp_key] = {
                "timestamp": ps["timestamps"][idx],
                "bag_timestamp": ps["bag_timestamps"][idx],
                "frame_id": ps["frame_ids"][idx],
                "body_model_type": ps["body_model_types"][idx],
                "num_joints": ps["num_joints"][idx],
                "translations": ps["translations"][idx],
                "rotations": ps["rotations"][idx],
            }

        np.savez_compressed(path.with_suffix(".npz"), poses_dict=poses_dict)
