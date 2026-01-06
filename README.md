# rclUE

This repository is a personal fork of [rclUE](https://github.com/rapyuta-robotics/rclUE), a ROS 2 ↔ Unreal Engine integration plugin originally developed by [Rapyuta Robotics](https://github.com/rapyuta-robotics).

The goal of this fork is to enable use of the plugin on Windows. While support for ROS 2 is more robust on Linux than it is on Windows, there exist valid reasons for wanting or needing to develop on Windows ([#94](https://github.com/rapyuta-robotics/rclUE/issues/94)).

Given the lack of public solutions, I have adapted the plugin for my own development needs and am sharing the results for those facing similar constraints.

## Quickstart (ROS 2 Jazzy + pixi, Windows)

The steps below assume you already have a `pixi` environment with ROS 2 Jazzy installed, plus a workspace you have built from source that contains the necessary packages (for example `zenoh_rmw` and friends).

1. **Prerequisites**
   - Unreal Engine 5.5.x installed.
   - Visual Studio 2022 with the Desktop development with C++ workload.
   - `pixi` environment that provides ROS 2 Jazzy; your ROS overlay is built and available at `<your_ws>\\install`.
   - This repository checked out under your Unreal project at `Plugins\\rclUE`.

2. **Open a build shell**
   - Start the `x64 Native Tools Command Prompt for VS 2022`.
   - `cd` to the Unreal project root (the folder that contains `ros2_zenoh.uproject`).
   - Enter the pixi environment: `pixi shell`.
   - (If you keep extra overlays) source them so `AMENT_PREFIX_PATH` and friends are set. Staying inside this pixi/ROS shell is required: Unreal inherits `PATH`/`RMW_IMPLEMENTATION`/`AMENT_PREFIX_PATH` from the launching process. Launching the editor elsewhere leads to missing DLLs or a different RMW (e.g., Fast DDS instead of `zenoh_rmw`).

3. **Generate project files**
   - Right-click `ros2_zenoh.uproject` and choose “Generate Visual Studio project files” (or run `UnrealVersionSelector.exe -projectfiles ros2_zenoh.uproject` from the same shell).

4. **Build the plugin**
   - Open the generated `ros2_zenoh.sln` in Visual Studio.
   - Select `Development Editor` and `Win64`, then build the solution. Visual Studio will build the `rclUE` plugin together with the project using the ROS headers and libraries from your pixi/overlay environment.

5. **Run**
   - From the same shell (so ROS env vars stay set), launch the editor: `"<Path to UnrealEngine>\Engine\Binaries\Win64\UnrealEditor.exe" ros2_zenoh.uproject`.
   - Use the provided ROS 2 Blueprint classes (e.g., publishers/subscribers) with your Jazzy graph. Ensure your ROS nodes run in the same environment so they pick up the same RMW implementation (e.g., `zenoh_rmw`).

Notes:
- The plugin ships with prebuilt third-party binaries in `ThirdParty/Win64`. If you rebuild ROS 2 or change RMW implementations, make sure your environment points to the matching build products (e.g., your `zenoh_rmw` build).
- Always launch the Unreal Editor and any external ROS 2 nodes from the same pixi/ROS-enabled shell so they agree on DLL search paths and the chosen RMW.

### Command-line build (no IDE)

From the pixi/ROS-enabled `x64 Native Tools` shell at the project root:
```
call "%UE_PATH%\Engine\Build\BatchFiles\Build.bat" ^
    -Target="ros2_zenohEditor Win64 Development" ^
    -Project="%CD%\ros2_zenoh.uproject" ^
    -WaitMutex -FromMsBuild
```
Replace `%UE_PATH%` with your Unreal install path (e.g., `C:\Program Files\Epic Games\UE_5.5`). This builds the editor target and the `rclUE` plugin in one go.

### If `ThirdParty/Win64/ros` is empty or missing

`rclUE.Build.cs` expects Windows binaries under `Plugins\rclUE\ThirdParty\Win64\ros` with three subfolders: `include`, `lib`, and `bin`. If they are missing, populate them from your pixi/ROS 2 Jazzy install (or your source-built overlay):

1. Locate your ROS install prefix inside the pixi environment or overlay (the directory that contains `include`, `lib`, `bin`).
2. Create `Plugins\rclUE\ThirdParty\Win64\ros`.
3. Copy **entire folders**:
   - `include` → `Plugins\rclUE\ThirdParty\Win64\ros\include`
   - `lib` (the `.lib` import libraries) → `Plugins\rclUE\ThirdParty\Win64\ros\lib`
   - `bin` (the matching `.dll`s) → `Plugins\rclUE\ThirdParty\Win64\ros\bin`
4. Ensure the copied set is consistent (all from the same ROS build and RMW, e.g., `zenoh_rmw`).
5. Rebuild using the command above (or via Visual Studio). Unreal will stage the DLLs next to the editor/game binaries automatically per `rclUE.Build.cs`.

Example (PowerShell, adjust paths):
```
$src = "C:\path\to\pixi\envs\ros2-jazzy\Library"   # or <your_ws>\install
$dst = "$PWD\Plugins\rclUE\ThirdParty\Win64\ros"

robocopy "$src\include" "$dst\include" /E
robocopy "$src\lib"     "$dst\lib"     *.lib
robocopy "$src\bin"     "$dst\bin"     *.dll
```

Alternatively, use the helper script in `Plugins\rclUE\ThirdParty\Win64\populate_ros.ps1`:
```
cd Plugins\rclUE\ThirdParty\Win64
.\populate_ros.ps1 -RosPrefix "C:\path\to\pixi\envs\ros2-jazzy\Library" -WorkspaceInstall "C:\path\to\ws\install"
```
`-WorkspaceInstall` is optional; when provided, it overlays your source-built packages’ include/lib/bin on top of the base ROS prefix. Keep both sources from the same ROS build/RMW.

## System Requirements

This fork is built and validated for the Windows + ROS 2 Jazzy + `zenoh_rmw` stack:
- **Operating System**: Windows 11
- **Unreal Engine**: Unreal Engine 5.5.4
- **ROS 2**: Jazzy Jalisco (pixi environment), with `zenoh_rmw`
- **Compiler/IDE**: Visual Studio 2022

If you use a different Unreal version, ROS distro/RMW, or Windows release, the prebuilt `ThirdParty/Win64` binaries may not match. In that case rebuild your ROS stack and point the plugin to those artifacts (see “If `ThirdParty/Win64/ros` is empty or missing”).

If this is the case, you will need to perform your own port. Below is a guide describing the process followed in creating this port; while it may not be a 1:1 walkthrough for every environment, it should serve as a solid foundation.

## Porting for Other Environments

### Prerequisites

Before you begin, make sure the following tools are installed on your system:
- Unreal Engine
- ROS 2 (binary or source)
- Git
- Python 3.x
- Visual Studio 2022 (with the `x64 Native Tools` command prompt)

#### 1. Clone the upstream branch that most closely matches your environment
```bash
git clone https://github.com/rapyuta-robotics/rclUE.git
cd rclUE

git checkout UE5.5_devel_jazzy   # or the branch that matches your UE/ROS combo
```

#### 2. Create a directory tree for the Windows binaries
```bash
cd ThirdParty
mkdir Win64\ros

cd Win64\ros
mkdir bin include lib
```

#### 3. Copy core ROS 2 artifacts into the directory tree
| From ROS 2 | To Plugin                    |
|------------|------------------------------|
| bin/*.dll  | ThirdParty/Win64/ros/bin     |
| include/** | ThirdParty/Win64/ros/include |
| lib/*.lib  | ThirdParty/Win64/ros/lib     |

You may choose to copy the folders in their entirety for convenience, or just the files that exist in the Linux reference layout (`ThirdParty/ros`) for a minimal footprint.

Additionally, add `yaml.dll` and `yaml.lib`–they are not present in the upstream plugin but are required for a successful Windows build.

#### 4. Build and add missing libraries
Depending on your ROS 2 installation, some packages expected by the plugin may be absent. Common add-ons are:
- `pcl_msgs`
- `rclc`
- `ue_msgs`

You must build these packages from source and copy their artifacts into the directory tree from **Step 2**.

1. Open an `x64 Native Tools Command Prompt for VS 2022` with administrator rights.
2. Install Colcon and some of its common extensions.
```bash
pip install colcon-common-extensions
```
3. Create a Colcon workspace and clone the required repositories
```bash
mkdir rclUE_ws\src
cd rclUE_ws\src

git clone https://github.com/ros-perception/perception_pcl.git
git clone https://github.com/ros2/rclc.git
git clone https://github.com/rapyuta-robotics/UE_msgs.git
# (Optional) checkout branches that match your ROS distro, e.g., jazzy
```
4. Build the workspace
```bash
# Do this in the workspace directory (e.g. rclUE_ws), NOT the src directory
colcon build
```

On success, your workspace directory should look something like this:
```
rclUE_ws
├── build
└── install
    └── pcl_msgs
        ├── bin
        ├── include
        ├── lib
        └── share
    ├── ...(rclc, ue_msgs, etc.)...
├── log
├── source
```

Copy the appropriate build artifacts to the plugin directory once more.

If all has gone well, the plugin should now be ready for use.

#### Troubleshooting

The `colcon build` command may fail. To resolve this issue, you will need to consult the `stdout_stderr.log` file in the folder of the package that failed to build.

For example, if `rclc` fails to build, then the relevant log will be located here:
`<WORKSPACE_DIRECTORY>\src\rclc\log\build_<TIMESTAMP>\rclc\stdout_stderr.log`

For `rclc`, your error message may look something like this:
```bash
test_action_server.obj : error LNK2019: unresolved external symbol rclc_executor_add_action_server referenced in function "private: virtual void __cdecl Test_rclc_action_server_Test::TestBody(void)" (?TestBody@Test_rclc_action_server_Test@@EEAAXXZ) [C:\ros2\rclUE_ws\build\rclc\rclc_test.vcxproj]
test_action_client.obj : error LNK2019: unresolved external symbol rclc_executor_add_action_client referenced in function "private: virtual void __cdecl Test_rclc_action_client_Test::TestBody(void)" (?TestBody@Test_rclc_action_client_Test@@EEAAXXZ) [C:\ros2\rclUE_ws\build\rclc\rclc_test.vcxproj]
C:\ros2\rclUE_ws\build\rclc\Release\rclc_test.exe : fatal error LNK1120: 2 unresolved externals [C:\ros2\rclUE_ws\build\rclc\rclc_test.vcxproj]
```

In this case, you may apply the following fix:
1. Open `<WORKSPACE_DIRECTORY>/src/rclc/rclc/include/rclc/executor.h`
2. Find the function with the name `rclc_executor_add_action_client`.
3. Above the function (before `rcl_ret_t`), add the following line: `RCLC_PUBLIC`.
4. Repeat steps 2 and 3 with the `rclc_executor_add_action_server` function.

Run `colcon build` again, and `rclc` should now build successfully. You will be likely be informed that `rclc_examples` has failed to build, but you may ignore this, as the plugin only requires the core package (i.e. `rclc`).

For other issues, you will need to consult the `stdout_stderr.log` specific to that package and troubleshoot on your own.

#### 6. Update the `.uplugin` and `rclUE.Build.cs` files

In the `.uplugin` file, add `Win64` to the section marked `WhitelistPlatforms`.

In the `rclUE.Build.cs` file, add the Windows libraries to the build process. If you're unsure how, feel free to reference the `rclUE.Build.cs` from this repository, which already does this.

#### 7. Place the `rclUE` folder into your Unreal Engine project's `Plugins` folder and update its `.uproject` file

Additionally, to the `Plugins` section of your project's `.uproject` file, add the following:
```bash
  {
    "Name": "rclUE",
    "Enabled": true
  }
```

#### 8. Remove old build artifacts (optional)
Delete the following folders from your project directory (if they exist) to force a full rebuild:
- Binaries
- DerivedDataCache
- Intermediate
- Plugins/rclUE/Binaries
- Plugins/rclUE/Intermediate
- Saved
- <PROJECT_NAME>.sln

#### 9. Build and run your project

Your project should now be ready to build and run!

#### Additional troubleshooting

If your project fails to build or run, check the `*.log` files in the `Saved` folder of the project directory for guidance on what to do.
If the log contains the message `missing import`, then you've forgotten to add that `.lib`/`.dll` to the plugin.
