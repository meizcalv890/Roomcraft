# Roomcraft

**An offline room and furniture planning application built with Flutter.**

Roomcraft helps interior designers, furniture makers, and DIY enthusiasts plan room layouts, design furniture, and visualize spaces before construction.

It supports free-form room shapes, curved edges, custom wall surfaces, furniture placement, and 3D visualization. All projects are stored locally on your device, so you can work without an internet connection or an account.

## The Problem

Planning rooms and custom furniture often involves switching between multiple tools for floor plans, measurements, furniture layouts, and construction details.

This can make the design process fragmented, time-consuming, and difficult to manage, especially when working with non-standard room shapes, curved walls, or spaces such as areas beneath staircases.

Roomcraft aims to bring these planning tasks together in one application.

## The Solution

Roomcraft provides an integrated workspace for room planning and furniture design.

You can draw room layouts, configure walls and custom surfaces, arrange furniture, and inspect your designs from multiple perspectives. For furniture makers, the furniture builder and cut list tools help translate designs into practical construction references.

The goal is to make spatial planning more accessible and keep the design workflow organized in one place.

## Features

### Room Planning
- Draw free-form room layouts using points and curved edges.
- Edit dimensions by dragging or entering precise measurements.
- Grid, snapping, and magnetic alignment for easier placement.
- Undo and redo support.
- Configurable measurement units.

### Walls and Custom Surfaces
- Create custom walls and surfaces, including under-stair spaces.
- Add shelves, cabinets, doors, and windows.
- Link walls to room edges for consistent 2D and 3D representation.
- Height-aware collision detection.

### Furniture Design
- Arrange furniture using straight or curved shapes.
- Build furniture using panels, thickness settings, and materials.
- Import custom 3D models in OBJ and STL formats.

### Visualization and Tools
- 2D floor plan and top view.
- Front and side elevations.
- Interactive 3D visualization with rotation and zoom.
- Two-point measurement tool.
- Walkway clearance checker.
- Cut list generation with estimated material waste.

### Export and Data Management
- Export floor plans as PNG and SVG at a 1:1 scale.
- Export and restore projects through JSON backup files.
- Keep multiple projects stored locally.
- Indonesian and English interface.
- Fully offline operation.

## Technology

Roomcraft is built with **Flutter and Dart**.

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development and UI |
| Dart | Application logic and core functionality |
| CustomPainter | Custom 2D drawing and rendering |
| Custom 3D rendering engine | 3D visualization |
| Hive CE | Local project storage |
| share_plus | File sharing and export |
| file_picker | File selection and 3D model import |

### Why Flutter?

Flutter provides a consistent UI framework and allows the application to be developed from a single codebase. Dart offers a structured programming environment for managing the application's features and logic.

CustomPainter was chosen to provide direct control over 2D rendering, while a custom 3D rendering engine gives Roomcraft flexibility in handling room geometry and furniture visualization.

Hive CE provides local storage without requiring a remote database or internet connection.

## Getting Started

### Download

1. Open the [Releases](../../releases) page.
2. Download the latest available APK.
3. Install the APK on your Android device.
4. Open Roomcraft and start creating a project.

No account or internet connection is required for normal use.

### Basic Usage

1. **Create a project** — Start a new room planning project.
2. **Draw the room** — Define the room shape using points, dimensions, and curved edges.
3. **Configure walls** — Add walls and custom surfaces where needed.
4. **Add furniture** — Place furniture from the catalog or build custom furniture.
5. **Inspect the design** — Switch between 2D, elevation, and 3D views.
6. **Use measurement tools** — Check distances, clearances, and furniture placement.
7. **Export or back up** — Save visual exports or create a JSON backup of your projects.

## Backup and Restore

Roomcraft stores project data locally on your device.

To protect your work:

- **Backup:** Open the backup option on the home screen to export your projects into a JSON file.
- **Restore:** Paste the contents of a backup file into the restore function.

Restoring projects does not overwrite existing data. Exact duplicates are skipped, while different projects are added as copies.

## Limitations

- Curved room edges are not yet represented in the 3D view.
- 3D model import currently supports OBJ and STL only.
- Imported model textures and original colors are not preserved.
- Complex 3D models may be simplified for performance.
- Large backup files may fail during text-based restoration.
- Local project data is not encrypted.

## License

Not specified yet.
