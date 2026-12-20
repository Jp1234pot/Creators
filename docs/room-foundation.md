# ROOM ZERO room foundation

This branch mirrors the verified room-system source and records the current template blockout pass. The Roblox place itself and template geometry remain in the Rustudio place; this repository contains source and documentation, not a serialized place file.

## Runtime hierarchy

- `ServerStorage/RoomTemplates`: seven authored templates grouped by category.
- `Workspace/ActiveRooms`: generated room instances only.
- `ServerScriptService/RoomSystem`: registry, generation, route, door, object, occupancy, team-route assignment and controller modules.
- `StarterPlayer/StarterPlayerScripts/RoomTransitionClient`: small client feedback layer for server-confirmed room entry or capacity blocks.
- `ReplicatedStorage/RoomSystem/Remotes`: `RoomState` is used for server-confirmed client feedback; `RequestRoomEntry` remains reserved and unused.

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

Geometry is a functional first-pass blockout, not final art. The classroom has the highest part count and remains an optimization candidate after visual review. Counts are recorded from the modeling pass and have not yet been independently recounted after recovery.

## Verified engineering state

- RoomRegistry validated all 7 templates with no registry errors.
- Room lifecycle test passed: Ready -> Active -> Inactive.
- Door generation/alignment passed with position error 0 and facing dot -1.
- Route isolation and route-aware generation passed.
- Object registration, lookup, state change and duplicate rejection passed.
- Unload cleanup passed for controller, object and route references.
- Additional V3 test passed: unloading a connected target clears its inbound door link and permits the source door to generate a replacement.
- The isolated V3 regression run completed **7/7 passing** after the recovery and link-cleanup changes.
- BasicRoom, RoomManager, RoomRegistry, RouteManager, DoorManager, ObjectManager, OccupancyManager, RoomOccupancyService and RouteAssignmentService all compiled with the Roblox Luau compiler in the current Rustudio place.
- A single-player Play-mode integration probe passed: a server Script registered the player to a route, generated a connected target room, established initial occupancy, then moved the player to the connected exit. The running RoomOccupancyService detected the transition and updated both player occupancy and the route's current room to the target.

## Known limits

- `RouteAssignmentService` exposes server-only team membership registration and route assignment APIs. It validates that a player's registered team matches the route's TeamId before assigning occupancy. The actual expedition lobby/team system is not implemented and must call these APIs from trusted server code.
- `RoomOccupancyService` polls at 0.15-second intervals, discovers initial occupancy only in the route's current room, and attempts a transition when the player is near a connected door's ExitPoint. It verifies route ownership and target-room occupancy before advancing the route's current room.
- `RoomTransitionClient` displays brief feedback sent by the server. It does not decide or authorize transitions.
- RouteManager supports route creation and room ownership, but no expedition/team assignment system currently assigns real players to routes.
- The automatic door transition is now verified for one player in a Play session. Multi-player occupancy, capacity contention, cross-team isolation and concurrent transitions remain unverified.
- The current Play probe used one client. It does not establish that multiple players on different routes remain isolated under concurrent movement.
- No frame-time or FPS benchmark has been completed. No performance improvement is claimed.
- The room templates use anchored parts and simple materials. Their visual quality, door clearance, lighting and prop collisions still need a deliberate visual review.
- Door links are represented by a server-side ObjectValue and are cleared when either connected room is unloaded.
- Occupancy polling no longer auto-enters arbitrary rooms elsewhere on a route. An untracked player may only be discovered inside the route's current room; leaving a tracked room requires an authorized connected-door transition path.

## Next engineering gates

1. Connect the real expedition/team lobby to RouteAssignmentService and establish the starting room/route lifecycle.
2. Add repeatable Play-mode integration coverage for capacity rejection, blocked cross-route doors, respawn recovery and cleanup.
3. Validate occupancy, capacity, cleanup and route isolation in a working multi-player Play session.
4. Review room geometry, marker orientation, door clearance, lighting and prop collisions visually.
5. Profile frame time and script cost on representative low-end hardware before making optimization claims.


## Expedition lifecycle integration

- Added `ExpeditionService` as a server-owned lifecycle API. `StartExpedition(id, members, startRoomId?)` creates a logical team identity, one route, and a generated starting room (defaults to `MainHall_01`). Each expedition receives a separate world slot with 512-stud spacing.
- The service validates connected and unique members, rejects players already assigned to another expedition, registers the team, assigns the route, and attaches character lifecycle handling.
- Character spawn and respawn are moved to the expedition route's current room EntryPoint; occupancy is then registered through `OccupancyManager`.
- `AddPlayer`, `RemovePlayer`, `EndExpedition`, `GetPlayerExpedition`, and `GetExpedition` provide the server-side lifecycle surface. Player departure detaches team and route state; the last member leaving ends and cleans up the expedition.
- Added `ExpeditionLifecycleTests`. In the current one-client Rustudio Play session, **11/11 exercised checks passed**, including start-room creation, route assignment, initial occupancy, duplicate-session rejection, cross-team route rejection, respawn recovery, and shutdown cleanup.
- The test suite supports a two-player branch, but it was **not exercised** because the current Play session had only one connected player. Concurrent multi-player route isolation remains unverified.
- No matchmaking, lobby UI, party invitation flow, or Roblox `Teams` instances have been added. The current place has no existing lobby/team implementation. The intended integration point is a trusted server lobby/controller calling `StartExpedition` with its validated player roster.


## Expedition lobby

- Added a server-authoritative party lobby using `ReplicatedStorage/RoomSystem/Remotes/ExpeditionLobby`.
- The server owns party membership, leader identity, invitation state, readiness, and expedition launch. Clients send action requests only; they cannot submit a roster or assign routes.
- Party leaders can invite connected players by user ID. Invitations expire after 45 seconds and require explicit acceptance. Party size is currently capped at four, and non-leader members must mark themselves ready before launch.
- Leadership transfers to a remaining member when the leader leaves. Player departure removes party membership and invalidates invitations sent by the departing player.
- The lobby launches through `ExpeditionService.StartExpedition`; party membership is cleared only after the expedition service accepts the roster.
- Added a mobile-friendly `ExpeditionLobbyClient` ScreenGui with create, invite, accept/decline, ready, start and leave controls.
- The new server service and client UI both compile with the Rustudio Luau compiler. The server bootstrap emitted its readiness message in Play mode. Full invitation acceptance and multi-client party-to-expedition flow have **not** been runtime-verified because only one client is available in the current session.
- The current lobby is a foundational in-session party flow, not matchmaking, persistent parties, cross-server invitations, or a finished lobby-world experience.
