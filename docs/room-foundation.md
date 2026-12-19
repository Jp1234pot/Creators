# ROOM ZERO room foundation

This branch mirrors the current Rustudio room-system source and records the room-template blockout pass.

## Runtime hierarchy

- `ServerStorage/RoomTemplates`: authored templates, grouped by size/category.
- `Workspace/ActiveRooms`: generated room instances only.
- `ServerScriptService/RoomSystem`: registry, generation, route, door, object, occupancy and controller modules.
- `ReplicatedStorage/RoomSystem/Remotes`: reserved room-entry and room-state remotes. They are not yet wired into a client transition flow.

## Current templates

| Template | Footprint | Geometry parts | Status |
|---|---:|---:|---|
| Office_01 | 20 x 10 x 20 | 12 | First shell blockout, retained for later refinement |
| StorageRoom_01 | 14 x 8 x 14 | 46 | Shelving, crates, ceiling light |
| Bathroom_01 | 14 x 8 x 14 | 24 | Tiled shell, mirror, sinks, stall and toilet |
| Classroom_01 | 24 x 10 x 20 | 109 | Board, teacher desk, student desks/chairs, windows |
| MainHall_01 | 34 x 12 x 28 | 33 | Reception, columns, benches, wayfinding panel |
| ElevatorHall_01 | 26 x 12 x 20 | 31 | Three elevator fronts, call panels, bench and directory |
| Arcade_01 | 26 x 10 x 20 | 41 | Five cabinet blockouts, counter and lounge seats |

Geometry is intentionally built from anchored parts with simple materials. This is a functional blockout, not final art. The classroom has the highest part count and should be a first candidate for later mesh/union or repeated-prop optimization after visual review.

## Performance and correctness notes

- Room templates are stored in ServerStorage and cloned only when generated.
- Room occupancy scans at 4 Hz, not every frame. This is a provisional baseline, not a proven FPS guarantee.
- Room bounds are non-colliding, non-touching and non-queryable; they are tracking volumes only.
- Room geometry uses anchored parts. No per-part heartbeat loops or per-frame client effects are introduced here.
- Strict Luau compilation was checked for RoomManager, DoorManager, OccupancyManager and RoomOccupancyService.
- The current persistent test runner reports 4/6 passing. Two failures remain unresolved in its controller initialization and unload cleanup cases. Do not treat the test suite as green.
- No multiplayer Play-mode occupancy/transition test or device FPS benchmark has been completed.
- Door connections currently store one-way source metadata. A server-authoritative transition bridge, adjacency checks and robust route assignment are still outstanding.
- Room template art is local to the Rustudio place at this stage; this repository branch contains the runtime source and this layout record, not a serialized place file or imported assets.

## Next engineering gates

1. Resolve and rerun the isolated room lifecycle/unload tests with fresh module instances.
2. Add route assignment and server-authoritative room transition validation.
3. Test occupancy, capacity, cleanup and route isolation in Play mode with multiple players.
4. Profile baseline frame time and script cost on representative low-end hardware before claiming any optimization.
5. Refine room silhouettes, lighting, prop scale, walkable clearance and visual identity after user review.
