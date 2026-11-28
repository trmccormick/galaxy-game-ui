class Admin::SimulationController < Admin::BaseController
  layout "dashboard"

  # Initial presentation scaffold only. This prototype is not connected to the
  # authoritative simulation runner or world-state persistence.
  def index
    @source_label = "Prototype layout — not connected to live simulation"
    @run_state = {
      mode: "Pre-player world build-out",
      status: "No simulation run connected",
      clock: "Unavailable",
      last_checkpoint: "Unavailable"
    }

    @time_controls = [
      { label: "Pause", detail: "Stop pre-player advancement" },
      { label: "Slow", detail: "0.1 game-days / second" },
      { label: "Moderate", detail: "0.5 game-days / second" },
      { label: "Fast", detail: "1.0 game-days / second" },
      { label: "Advance to time", detail: "Run all intervening simulation activity" }
    ]

    @buildout_workstreams = [
      {
        name: "Luna settlement foothold",
        objective: "Establish the initial crew-capable lava-tube settlement with inflatable habitat modules and surface equipment.",
        relationship: "Initial settlement objective"
      },
      {
        name: "Lunar PSR ice operations",
        objective: "Establish permanently shadowed crater-ice extraction and handling; initial operations require crew activity.",
        relationship: "Foundational resource operation"
      },
      {
        name: "Lava-tube sealing and expansion",
        objective: "Continue tube sealing robotically while developing the enclosed settlement and supporting infrastructure.",
        relationship: "Settlement construction and expansion"
      },
      {
        name: "Lunar manufacturing",
        objective: "Use regolith processing and 3D printing for panels, I-beams, and settlement structures, with later capacity for larger orbital assemblies.",
        relationship: "Settlement industry that can support orbital construction"
      },
      {
        name: "L1 logistics",
        objective: "Move lunar output and Earth-supplied high-tech equipment through the first L1 Depot, enabling later orbital infrastructure.",
        relationship: "Planned logistics sequence"
      }
    ]

    @inspection_categories = [
      "AI Manager objectives, decisions, and execution history",
      "Inventories, stored volatiles, and resource consumption",
      "Construction results and deployed infrastructure",
      "Equipment condition, maintenance, and failures",
      "Unexpected events, blockers, and recovery actions"
    ]
  end
end
