# MeowClient

MeowClient is a standalone macOS application for opening MeowEngine game projects. It builds with AppKit and Foundation. The selected editor runs as a separate process.

## Build

Choose **Run MeowClient** in the workspace’s CLion Run menu to build and launch the app.

From the workspace root, with Xcode command-line tools, CMake 4.1 or later, and Ninja:

```sh
client=meowengine/installer/client
cmake -S "$client" -B "$client/.cache/native" -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build "$client/.cache/native"
ctest --test-dir "$client/.cache/native" --output-on-failure
open "$client/.cache/native/MeowClient.app"
```

## Create a project

Choose **New Project…** or press **⌘N**. Enter a name and choose its parent directory. MeowClient creates the new folder with `Sandbox.yml`, `assets/world/`, `shaders/compiled/`, and `source/`, then selects it in the saved project list. Open it to start from the Engine’s default scene and docked editor layout. On first launch the editor creates `assets/layout.ini`. Later launches load that project’s saved layout. If a folder with that name exists, choose another name.

## Open projects

1. Click **Choose…** and select a MeowEngine checkout, its enclosing workspace, or an installed Engine SDK.
2. On the first Engine selection, MeowClient adds valid projects from the checkout's sibling `meowprojects/` directory. Use **Add Project…** for projects elsewhere. Select the folder containing `Sandbox.yml` or its parent if the game lives in `game/`.
3. Double-click a project or select it and click **Open Editor**. **Remove** only removes the selected entry from MeowClient's list.

The Engine location and project list persist in macOS preferences. For projects in the selected checkout's workspace, MeowClient looks for `.cache/clion-native/editor/MeowStandalone` first. This opens Bharat with the editor built by **Run Bharat Editor**. Otherwise it uses the checkout's shared editor or the editor in the selected SDK. Build or install an editor before opening a project. MeowClient can run natively on Apple Silicon, and the current x86_64 editor build requires Rosetta there.

See the [Engine guide](../../markdowns/how_to_build.md) for building the shared editor and SDK.
