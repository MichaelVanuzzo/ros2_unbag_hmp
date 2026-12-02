# ros2_unbag_hmp

ROS 2 bag extraction workspace and custom `HumanPose` export routines built on [`ros2_unbag`](https://github.com/ika-rwth-aachen/ros2_unbag) for the [**RT-HMP**](https://github.com/MichaelVanuzzo/rt-hmp) (Real-Time Human Motion Prediction) framework.

It bundles a fork of `ros2_unbag` ([`MichaelVanuzzo/ros2_unbag`](https://github.com/MichaelVanuzzo/ros2_unbag), extending the upstream tool with bag-level recording timestamp forwarding and `visualization_msgs/MarkerArray` timestamp extraction) together with custom export routines in `human_pose_export_routine.py` for `rt_hmp_interfaces/msg/HumanPose` messages.

## Requirements

- Python `>=3.8` with `venv`
- ROS 2 (tested with Humble and Jazzy)
- `rt_hmp_interfaces` built and sourced in your ROS 2 workspace when exporting `HumanPose` topics

## Setup

1. Clone this repository recursively and create the virtual environment:

   ```bash
   git clone --recursive https://github.com/MichaelVanuzzo/ros2_unbag_hmp.git
   cd ros2_unbag_hmp
   ./setup_venv.sh
   ```

2. Activate the virtual environment with ROS 2 Python bindings (`Humble` and `Jazzy` are detected automatically):

   ```bash
   source ./activate.sh
   ```

## Usage

### Custom `HumanPose` Export Routines

`human_pose_export_routine.py` provides three single-file export formats for `rt_hmp_interfaces/msg/HumanPose`:

| Format Identifier | Output Extension | Description |
| :--- | :--- | :--- |
| `HumanPose/json` | `.json` | Dictionary keyed by header timestamp (ns) with pose metadata, bag timestamp, translation, and rotations. |
| `HumanPose/csv` | `.csv` | Tabular export with header/bag timestamps, root translation, and flattened joint rotations. |
| `HumanPose/numpy` | `.npz` | Compressed NumPy archive (`poses_dict`) containing per-frame timestamps, `translations` (`(3,)`), and `rotations` (`(J, 3)`). |

Install the custom routine once into your environment (or pass `--use-routine human_pose_export_routine.py` per invocation):

```bash
ros2 unbag --install-routine human_pose_export_routine.py
```

Then export a ROS 2 bag from the CLI (remember to source the workspace containing `rt_hmp_interfaces` as well):

```bash
ros2 unbag /path/to/bag --export /pose_estimation/xsens2smpl/human_pose:HumanPose/numpy
```

Or launch the interactive GUI:

```bash
ros2 unbag --gui
```

For full CLI, JSON config file, and resampling documentation, see [`ros2_unbag/README.md`](ros2_unbag/README.md) and the upstream [`ika-rwth-aachen/ros2_unbag`](https://github.com/ika-rwth-aachen/ros2_unbag) repository.

## Citation & Acknowledgements

Built on [`ika-rwth-aachen/ros2_unbag`](https://github.com/ika-rwth-aachen/ros2_unbag) (MIT License, Institute for Automotive Engineering (ika), RWTH Aachen University).

If you use these HMP export tools or the RT-HMP framework, please cite:

```bibtex
@article{vanuzzo2026rthmp,
  title   = {RT-HMP: A Modular and Extensible Framework for Real-Time Human Motion Prediction},
  author  = {Vanuzzo, Michael and Amadio, Fabio and Guidolin, Mattia and Ivaldi, Serena and Reggiani, Monica},
  journal = {IEEE Robotics and Automation Letters},
  volume  = {11},
  number  = {11},
  pages   = {13207--13214},
  month   = {nov},
  year    = {2026},
  doi     = {10.1109/LRA.2026.3737043}
}
```

## License

MIT License; see [LICENSE](LICENSE). The `ros2_unbag` submodule retains its upstream MIT License ([`ros2_unbag/LICENSE`](ros2_unbag/LICENSE)).
