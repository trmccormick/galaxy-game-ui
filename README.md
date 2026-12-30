# Galaxy Game UI

This repository contains the separate Rails 8.1 application used to develop and implement GalaxyGame's frontend views, rendering, presentation, and UI interactions.

## Responsibility boundary

- **Main `galaxyGame` application:** authoritative game data and domain behavior, simulation, JSON data, backend services/API, asset generation, asset identity and source-side asset delivery contracts.
- **This `galaxy-game-ui` application:** frontend routes/views, JavaScript renderers, presentation, navigation, interaction behavior, and adapters that consume data and assets supplied by the main application.
- **Cross-repository integration:** UI work may expose missing or awkward data requirements. Record those findings and coordinate a minimal contract with the main application; do not create a second simulation/backend or assume an API contract that has not been verified.

The UI is progressively receiving existing view work from the main GalaxyGame application. This is a porting and responsibility shift, not a completed migration: inspect current source and already-ported code before assigning or duplicating work. Main-app asset generation remains in the main repository; consuming and displaying those assets is frontend work here.

## Project documentation

Start with the [UI project wiki](docs/wiki/README.md). It documents interface intent, presentation behavior, architecture, porting, and integration planning. Main-app wiki pages remain authoritative for game-domain rules and product intent.

The [JavaScript Reuse, Porting, and Module Plan](docs/wiki/javascript-reuse-and-porting-plan.md) records the reuse-first approach. Inspect existing GalaxyGame JavaScript/renderers and assets before implementing replacements. Preserve behavior where practical and adapt only what is needed for this UI application.

## Data and integration status

The main application is Rails 8 as well. The intended long-term separation is a main-app-owned data/API boundary consumed by this UI application, but that split is not complete. Existing Rails lookup services and read-only development JSON mounts are prototype integration mechanisms, not proof that a production API contract is implemented.

Mock and fixture data may be used for presentation experiments when clearly identified. It must not be mistaken for authoritative game data, live simulation state, or an approved API schema.

## Current implementation

Planetary and Space Player pages are present in this repository. Their existence does not mean their data paths are fully live or API-backed. The Player Surface route/view/renderer was not found in the inspected source snapshot. Re-check current code before treating any port task as complete.
