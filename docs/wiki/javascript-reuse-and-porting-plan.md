# JavaScript Reuse, Porting, and Module Plan

**Status:** Proposed technical direction — for owner review  
**Last updated:** 2026-11-19

This page records the reuse-first direction for bringing existing GalaxyGame view JavaScript and EVE Dashboard presentation/interaction code into the Rails 8 prototype. It is a porting plan, not authorization to begin implementation. The prototype's immediate goal is to demonstrate views using data supplied by Rails (including Rails-loaded local JSON or clearly identified mock data) and help identify future API data requirements—not to build a production-functional application.

EVE Dashboard is the independently developed Python application shared by the user's friend; it connects to the EVE Online API and is distinct from EVE Online itself. The user has approved copying shared JavaScript into the GalaxyGame prototype for testing. Keep copied-source provenance visible, inspect dependencies, and distinguish temporary prototype use from any later production adoption. Do not claim ownership of the source application or assume its license covers production redistribution.

## Space Operations visual reference and API-backed tuning

**OWNER-CONFIRMED CLARIFICATION — 2026-12-19**

The **GalaxyGame Space Operations views** draw presentation and interaction inspiration from the independently developed **EVE Dashboard** application. This is a distinct reference from the view-scale inspirations used elsewhere in GalaxyGame: SimEarth for the planetary/celestial view, Freeciv / Civilization II for the initial strategic surface view, and SimCity for the future settlement view.

The JavaScript work discussed for this UI is to port/adapt selected EVE Dashboard modules as **working examples of presentation and interaction patterns**. These examples are intended to help tune the Space Operations experience against a functioning GalaxyGame API and real, authoritative data. They are not an EVE Dashboard clone, a source of GalaxyGame domain rules, or a substitute for the API. Preserve useful behavior while replacing EVE-specific data shapes, terminology, endpoints, and assumptions with GalaxyGame adapters and contracts.

Known reference modules include `fleet_map.js`, `fleet_builder.js`, `fleet.js`, `market.js`, `chain.js`, `assets.js`, `wealth.js`, and `structures.js`. Recover and inspect the original/current prototype copies before assuming which modules have actually been ported. The prior audit recorded no EVE-derived copies in the active prototype at that time; recheck current state rather than treating the examples as already integrated.

The API remains the authority for operational state, locations, movement, communications, reports, and events. Use fixtures or clearly identified mock payloads only as temporary scaffolding; do not treat them as API contracts. Once the relevant API slice is working, use the ported examples to tune view behavior, data mapping, freshness/loading/error states, and interaction against the real contract. This clarification does not authorize API or UI implementation by itself.

## Relationship to the GalaxyGame movement and view roadmap

The domain roadmap and this UI porting plan have different ownership:

- The [GalaxyGame Travel, Transit, and Mobile-Entity Movement wiki](https://github.com/trmccormick/galaxyGame/blob/upgrade/rails-8.2/docs/wiki/engineering/travel_and_movement.md#plan-of-work-and-dependency-gates) owns the movement-domain boundaries, authoritative state requirements, and dependency order across spacecraft travel, surface-unit movement, API exposure, and the planetary/surface/settlement views.
- This page owns UI-side reference recovery, JavaScript adaptation, module organization, and presentation/integration behavior.
- The [Space Operations live API and spatial-data readiness task](https://github.com/trmccormick/agent-tasks/blob/main/projects/galaxy-game-ui/tasks/hold_for_review/2026-12-12-HIGH-SPACE-OPERATIONS-LIVE-API-AND-SPATIAL-DATA-READINESS.md) is the bounded downstream work item; it must consume GalaxyGame API contracts rather than define simulation behavior.

For movement-dependent UI, the dependency is: verified backend movement and position state → working API contract → UI adapter/data mapping → presentation and interaction tuning with the adapted EVE Dashboard examples. Do not reverse this order by using frontend interpolation, EVE data structures, or mock fixtures as substitutes for missing authoritative movement state.

The three planetary scales remain distinct: planetary/celestial (SimEarth-inspired), strategic surface (Freeciv / Civilization II-inspired), and future settlement (SimCity-inspired). Space Operations' EVE Dashboard inspiration is a separate operational UI reference, not another planetary scale. The settlement view remains future work; no UI porting task should imply it exists today.

## 1. Guiding approach

- Recover and inspect any JavaScript already copied or adapted into galaxy-game-ui before creating a second implementation.
- First inspect and reuse the actual main-game view JavaScript, renderers, data-loading paths, and image assets. Planetary, Surface, and Space are port/adaptation targets, not blank-page redesigns.
- Use confirmed existing Planetary data for Earth, Mars, Venus, and Titan; reuse existing Surface data and tileset images.
- Reuse EVE Dashboard JavaScript such as wealth, fleet, chain, map, assets, market, and other useful modules as appropriate. Adapt GalaxyGame terminology and data mappings while preserving working behavior. EVE terminology and game rules are not imported.
- For prototype work, copying shared JavaScript is acceptable for testing; record exact source file/origin, copied or modified prototype paths, required libraries, and what was adapted. Before production release, review source licensing, third-party licenses, and permissions separately.
- Do not rewrite fleet, chain, renderer, or dashboard modules merely to fit the prototype. Add small adapters, configuration, or compatibility support only where needed.
- GalaxyGame JSON files are backend data sources, not browser assets. Rails services/controllers load and resolve the required records, then provide a focused display payload to the frontend. Clearly identified mock data may use the same controller-to-view payload boundary.
- Browser JavaScript must not fetch or parse GalaxyGame universe/system JSON files directly, know filesystem paths, or implement its own system/body lookup. Keep source selection, file access, lookup, and authoritative data preparation in Rails.
- Separate reusable presentation behavior from GalaxyGame-specific data mapping. Record data needs and gaps as evidence for later API design; do not treat prototype fixtures as API contracts.
- Keep authoritative state and game rules in the main application. Do not build production API operations or duplicate simulation logic in the prototype as part of this exercise.
- Work within the existing Rails/Importmap/Stimulus foundation unless inspection shows a concrete need to change it; do not introduce a new build system or dependency merely because a source module used one.

## Completion Status (2026-11-08)

| Step | Description | Status |
|------|-------------|--------|
| Step 0 — Recover/audit existing JS copies | Inspected current branch; no EVE JS copies found in active prototype | ✅ Completed |
| Steps 1–8 — Porting sequence | Not yet started (implementation) | ⏳ Pending |

**Previous prototype audit finding (2026-11-08):** No EVE-derived JavaScript files were found copied or adapted into the active `galaxy-game-ui` prototype at that time. The six known reference modules (`fleet_map.js`, `market.js`, `chain.js`, `assets.js`, `wealth.js`, `structures.js`) had been examined in earlier work, but their original source location/revision was not recorded in this repository. This is not an instruction to rebuild them from scratch. Recover the original source or the previously supplied files, inspect current prototype copies and dependencies, then adapt the useful modules to GalaxyGame terminology and data. Reconfirm this audit against the current branch before implementation.

**Screenshot evidence:** Current UI screenshots are available at `docs/wiki/assets/screenshots/galaxy-game-ui/`. These show the actual rendered pages where adapted EVE patterns would eventually be integrated (dashboard tables, navigation panels, admin console).

---

## 1A. Original EVE Dashboard source location

The original EVE Dashboard application is a separate local Python project under:

`/Users/tam0013/Documents/git/eve-dashboard/`

The JavaScript modules were previously supplied/reviewed from that project. They are not part of the GalaxyGame main repository. Recover the original modules from this local source before adapting them; do not recreate them from descriptions or copy EVE application backend behavior. Known modules include `fleet_map.js`, `fleet_builder.js`, `fleet.js`, `market.js`, `chain.js`, `assets.js`, `wealth.js`, and `structures.js`.

## 2. Reference-file inventory

The following files were reviewed in earlier sessions and are the known reference set.

| Reference file | Existing pattern | Evidence | Reuse assessment | Galaxy Game adaptation |
|---|---|---|---|---|
| fleet_map.js | SVG map, pan/zoom, markers, routes, tooltips, context menus, shortest-path interaction | REPORTED (code-derived from previously examined JS file) | **Adapt selectively** | Map canvas and interaction controller for star-system/spatial views. Replace EVE objects, route semantics, data contracts, and actions with Galaxy Game concepts. |
| fleet_builder.js | Character/team selection, grouping, ordering, favourites, and quick-action patterns | REPORTED (code-derived from user-supplied reference file) | **Adapt selectively; not a direct port** | Reframe around named craft and optional operational/task groups. GalaxyGame craft are autonomous assets commanded remotely; do not import pilots, characters, EVE fleet membership assumptions, localStorage preferences, or EVE endpoints. |
| market.js | Searchable/filterable table, sorting, summary metrics, refresh | REPORTED (code-derived from previously examined JS file) | **Strong candidate to adapt** | Generic table/search/filter/sort pattern for market and other data-heavy workspaces. Keep market-specific columns and transaction behavior separate. |
| chain.js | Interactive network graph, editing, pan/zoom, links, contextual details | REPORTED (code-derived from previously examined JS file) | **Adapt selectively** | Possible infrastructure/logistics/network visualization. Do not assume EVE chain topology maps directly to Galaxy Game networks. |
| assets.js | Multi-select filters, select all/none, indeterminate state, typeahead | REPORTED (code-derived from previously examined JS file) | **Strong candidate to adapt** | Reusable filter/selection controller for assets, inventories, and other bulk-selection interfaces. |
| wealth.js | Analytics chart, grouping, filters, shared selection, transaction drill-down | REPORTED (code-derived from previously examined JS file) | **Adapt selectively** | Possible economy/finance analytics after authoritative transaction and history data are available. |
| structures.js | Delegated clipboard actions and feedback | REPORTED (code-derived from previously examined JS file) | **Small reusable pattern** | Shared clipboard utility/controller for identifiers, coordinates, or other copyable values. |

The table identifies patterns, not verified current prototype file paths. Exact source locations, licensing/provenance, dependencies, and whether copies already exist must be checked in the current repository before a task is drafted.

## 3. Port, adapt, or create

### A. Port/adapt from the shown references

#### Map interaction — fleet_map.js

Potentially reusable:
- SVG or canvas interaction structure, depending on the actual reference implementation;
- pan and zoom;
- marker selection and hover details;
- layer/filter toggles;
- selected-object information panel;
- keyboard/mouse interaction patterns.

Must be redesigned:
- Galaxy Game object types and hierarchy;
- coordinates, scale, and map projection;
- route and travel semantics;
- object visibility and access rules;
- action menus and backend endpoints;
- empty/loading/error behavior.

**Candidate destination:** a focused map controller/module plus a Galaxy Game map data adapter. Exact filenames are OPEN.

#### Craft operations and grouping — fleet_builder.js

Potentially reusable interaction patterns, subject to a later task-specific source/dependency review:
- selecting craft by their GalaxyGame ship/craft names and displaying their operational status and current location;
- grouping selected craft for a defined task or operation where the workflow calls for it;
- ordering, filtering, favouriting, and quick-selection patterns;
- presenting an assigned objective/destination separately from the craft's current state.

GalaxyGame's model is craft-centered, not character-centered. Craft are automated operational assets. Players and authorized Admin/AI Manager workflows assign objectives remotely; craft execute through their onboard automation and the AI Manager according to their capabilities and available communications. Do not model pilots/characters as the controlling identity, imply direct piloting, or assume every craft must belong to a fleet. A craft may operate independently or be associated with an optional task/operational group. Names, locations, status, assignments, permissions, communication reach, and execution results must come from GalaxyGame data/services; frontend interactions do not create authoritative operations.

Do not port the EVE module wholesale. Its browser localStorage preferences, EVE character/team schema, and `/fleet/*` endpoints are not GalaxyGame contracts. Keep the Player and Admin workflows distinct even if they share a presentation helper.

**Candidate destination:** a small craft-selection/grouping interaction module or feature-specific controller, only after a concrete Player or Admin workflow is selected. This is separate from the first Sol Space map slice, which only needs map pan/zoom and object selection.

#### Data-table interaction — market.js

Potentially reusable:
- local filtering and sorting of an already-authorized result set;
- search input behavior;
- selected-row state;
- summary/header refresh pattern;
- separation between table presentation and data retrieval.

Must be redesigned:
- API response mapping;
- columns and formatting;
- pagination/large-result handling;
- market-specific price/offer/transaction semantics;
- server-side filtering if result volume requires it.

**Candidate destination:** shared table/filter behavior with feature-specific market configuration. Do not turn one large market module into a generic framework prematurely.

#### Multi-select and typeahead — assets.js

Potentially reusable:
- select-all/select-none behavior;
- indeterminate checkbox state;
- multiselect filter state;
- typeahead/search interaction;
- accessible keyboard behavior, if present and verified.

**Candidate destination:** a small reusable selection/filter controller used by asset and other list screens.

#### Network visualization — chain.js

Potentially reusable:
- graph pan/zoom;
- node and edge selection;
- contextual details;
- editing interaction patterns where appropriate.

Must be redesigned:
- graph meaning and topology;
- permitted node/edge operations;
- authoritative graph data and validation;
- whether editing belongs in the player interface at all.

**Candidate use:** a later infrastructure/logistics relationship view, only if a real Galaxy Game workflow requires it.

#### Analytics — wealth.js

Potentially reusable:
- chart grouping and filter interactions;
- linked chart/table selection;
- drill-down interaction;
- updating a chart from selected filters.

Must be redesigned:
- metrics and units;
- aggregation rules;
- time windows and data freshness;
- financial meaning and permissions.

**Candidate use:** economy or operations analytics after backend data contracts exist. Not a first-slice dependency.

#### Clipboard — structures.js

Potentially reusable:
- delegated click handling;
- copying a value;
- success/failure feedback;
- avoiding one handler per repeated control.

**Candidate use:** shared utility/controller, low complexity and potentially useful across many screens.

### B. Create specifically for Galaxy Game

| Proposed module responsibility | Why it is new |
|---|---|
| Application navigation/context | Must distinguish current player location, selected object, and query scope. |
| API client/request conventions | Must establish consistent Rails API requests, errors, credentials, and response handling. |
| Galaxy Game data adapters | Must map actual API resources into view-specific display models without inventing game rules. |
| Celestial-body layer/workspace controller | Must coordinate Monitor, Planetary, Surface, and selected inspection context. |
| Player workspace orchestration | Must manage page-level state and shared context without making a fixed dashboard the architecture. |
| Admin-specific interaction modules | Must respect the separate admin audience, routes, and permissions. |
| Notifications/status presentation | Must represent authoritative operation results and data freshness. |

These are responsibility areas, not a required list of files. Split modules only when current implementation and tests justify it.

## 4. Proposed JavaScript organization

**DIRECTION:** Start from the existing Rails JavaScript entry point, Importmap, and Stimulus. Prefer feature-focused controllers/modules over a large global script. Exact directory layout is OPEN pending inspection of current code and any recovered EVE adaptations.

Illustrative organization:

```text
app/javascript/
  application.js
  controllers/
    application_context_controller.js
    map_controller.js
    data_table_controller.js
    multi_select_controller.js
    celestial_body_controller.js
    clipboard_controller.js
  services/
    api_client.js
  adapters/
    galaxy_map_adapter.js
    market_data_adapter.js
    asset_data_adapter.js
  features/
    map/
    assets/
    market/
    celestial_body/
```

This is illustrative. Avoid creating empty folders or generic abstractions before there are two or more real consumers. A behavior can begin as a small Stimulus controller and be extracted only when reuse is demonstrated.

### Module boundaries

- **Controller:** binds browser interactions to a screen or component.
- **Presentation helper:** formatting and small DOM/presentation operations.
- **API client:** request conventions, credentials, parsing, and consistent error handling.
- **Adapter:** translates a known API response into the shape required by a view.
- **Backend service:** authoritative lookup, validation, calculations, permissions, and durable changes.

A frontend adapter must not duplicate authoritative game rules. It may format or organize values for display.

## 5. Integration with Rails and Stimulus

The inspected prototype foundation uses Importmap, Turbo, and Stimulus. Unless the current branch has changed, a reasonable starting pattern is:

1. Rails renders the page shell and data attributes needed to identify the feature/context.
2. Stimulus connects the relevant controller to the DOM.
3. Rails supplies the data through controller-rendered payloads or a Rails endpoint/request; the source may be local JSON read by Rails today and an API/provider later.
4. A frontend presentation adapter maps the Rails response to display-ready values without knowing the underlying file or source.
5. The controller updates the relevant view region and presents loading, empty, and error states.
6. Any state-changing action is submitted to Rails, where authentication, authorization, validation, and persistence are enforced.
7. The UI reflects the confirmed backend result; it does not claim success before the response.

Do not choose React, Vue, or another framework as a prerequisite. Revisit the frontend framework only if concrete workflow complexity demonstrates that the current foundation is insufficient.

### Data ownership and EVE map adaptation

The EVE `universe.min.json` file is a reference for understanding a compact universe data shape and may be used as an offline analysis/test fixture while developing the Rails data path. It is not a GalaxyGame runtime asset and must not be fetched by browser JavaScript. For the four-system experiment, Rails should resolve the four actual GalaxyGame systems from their authoritative sources and provide a compact, display-ready payload (system identity/name, coordinates or layout positions, and only real relationships supported by GalaxyGame data). The adapted map JavaScript consumes that payload and owns only presentation/interaction such as rendering, pan/zoom, selection, and visual highlighting. Any EVE `fetch('universe.min.json')`, EVE pathfinding assumptions, security coloring, and `/fleet/route` request must be removed or replaced with explicit Rails-provided GalaxyGame data/services.

The same boundary applies to craft interactions: Rails supplies craft identity, name, location, status, assignment, communication freshness, and authorized actions; JavaScript renders and manages transient UI interaction. It must not read craft/system JSON files or invent authoritative state.

## 6. Suggested porting sequence

This is a dependency-aware proposal, not an approved implementation schedule.

| Sequence | Candidate | Reason | Prerequisites |
|---|---|---|---|
| 0 | Recover/audit existing JS copies and adaptations | Avoid duplicate work and preserve prior useful code | Current branch and local work available for inspection |
| 1 | API client/request convention | Needed for all API-backed features | Agree first API slice and auth/CSRF behavior |
| 2 | Small data-table/filter pattern | Broad utility; relatively easy to verify | One real list endpoint/workflow |
| 3 | Multi-select/typeahead behavior | Useful reusable interaction | Confirm list-screen use case and accessibility |
| 4 | Clipboard feedback pattern | Small shared utility | Confirm current browser support and existing code |
| 5 | Map interaction | High-value but more domain-dependent | Real map data, scale/coordinate semantics, selected-object contract |
| 6 | Celestial-body layer controller | Central Galaxy Game inspection workflow | Reconcile main game's Monitor/Planetary/Surface behavior |
| 7 | Network visualization | Specialized | Confirm infrastructure/logistics workflow and graph meaning |
| 8 | Analytics/drill-down | Specialized | Real metrics, aggregation, and history API contracts |

The first vertical slice may change this order. The chosen workflow, not this table, determines what should be ported first.

## 7. Porting checklist

For each reference file:
- [ ] Locate the original file and record its repository/source and revision (including the user-supplied `fleet_builder.js` reference).
- [ ] Search the current prototype and local working tree for copies, partial ports, or related controllers.
- [ ] Identify dependencies, global variables, selectors, CSS assumptions, endpoints, and data shapes.
- [ ] Separate generic interaction behavior from EVE-specific domain logic.
- [ ] Identify accessibility, keyboard, touch, and responsive behavior.
- [ ] Map required data and actions to real Galaxy Game domain/API sources.
- [ ] Remove EVE-specific names, assumptions, and endpoints from the adapted implementation.
- [ ] Add tests for pure behavior and controller interactions where practical.
- [ ] Verify in the running application at desktop and relevant narrow widths.
- [ ] Record what was reused, rewritten, omitted, and why.

Do not copy a reference file and rename its functions as a substitute for this review.

## 8. API and state boundaries

JavaScript may own:
- current selected row/marker/tab;
- open/closed panels and menus;
- temporary filter/search input;
- map viewport and visual layer selection;
- transient loading indicators;
- optimistic presentation only where rollback and server confirmation are handled correctly.

Rails/backend must own:
- permissions and access checks;
- game rules and calculations;
- resource availability and inventory truth;
- transaction and market outcomes;
- research/manufacturing validity and progress;
- movement, location, and operational state;
- durable player/admin changes.

The API contract should provide enough information for the screen to explain what happened, including validation failures and unavailable actions. The frontend should not infer permission from the presence of a button or from a hidden control.

## 9. Open questions

- Where are the original EVE reference files stored, and what exact revisions were shown?
- Which of these files have already been copied or partially adapted into the current prototype?
- Do any reference files depend on libraries or global page structures not present in the prototype?
- Which first workflow best exercises the API/JavaScript boundary?
- Should shared behaviors be Stimulus controllers, plain ES modules, or a combination? Initial direction: use existing Stimulus foundation and extract plain modules for reusable logic.
- What map rendering approach best fits actual Galaxy Game spatial data and expected scale?
- Which interactions need server-side search/filtering rather than client-side filtering?
- What update cadence is required for each screen?

## 10. Relationship to future tasks

A task that ports a reference should link to this page and name:
- the exact reference file and source revision;
- the exact current prototype file(s) inspected;
- the interaction behavior in scope;
- EVE-specific behavior to remove;
- Galaxy Game API/domain dependencies;
- tests and rendered verification required.

A task should not simply say "port fleet_map.js" or "port market.js." It must define the specific Galaxy Game workflow and behavior to preserve. This wiki remains the roadmap and design rationale; agent-tasks should contain only the bounded execution request.
