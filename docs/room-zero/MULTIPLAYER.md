# PROJECT: ROOM ZERO — Routes and Multiplayer

## Experience topology

ROOM ZERO is planned as a Roblox Experience with multiple Places.

| Place | Purpose |
|---|---|
| Lobby | Main menu, parties, invitations |
| Expedition | Actual exploration |

Each expedition party receives a private server. Inside that server, players can form multiple teams.

## Team behavior

Teams can:

- Vote independently.
- Choose different routes.
- Depart independently.
- Explore their own assigned routes.

Teams cannot enter another team's assigned route.

Teams share the same expedition server, while their routes and interpretations remain independent.

## Open engineering questions

- Party creation, invitations, and rejoining.
- Team formation and membership changes.
- Route assignment and access enforcement.
- Voting lifecycle and tie handling.
- Server-authoritative route ownership.
- Player disconnect, reconnect, and recovery behavior.
- Cross-Place teleport failure handling.
