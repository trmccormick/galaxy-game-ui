class Admin::AiManagerLibraryController < Admin::BaseController
  layout "dashboard"

  # Display-only fixtures for the shared task and mission libraries.
  # The V2 source definitions in the main game are experimental examples,
  # not evidence that this prototype is connected to a live execution engine.
  def tasks
    @tasks = task_fixtures
  end

  def task
    @task = task_fixtures.find { |item| item[:id] == params[:id] }
    raise ActiveRecord::RecordNotFound unless @task
  end

  def edit_task
    @task = task_fixtures.find { |item| item[:id] == params[:id] }
    raise ActiveRecord::RecordNotFound unless @task
    raise ActiveRecord::RecordNotFound unless @task[:document]

    @task_json = JSON.pretty_generate(@task[:document])
  end

  def missions
    @missions = mission_fixtures
  end

  def mission
    @mission = mission_fixtures.find { |item| item[:id] == params[:id] }
    raise ActiveRecord::RecordNotFound unless @mission

    @linked_tasks = @mission[:tasks]
  end

  private

  def task_fixtures
    source_tasks = load_source_task_documents.map do |filename, document|
      task_id = document["task_id"].to_s
      {
        id: task_id.start_with?("task_") ? task_id : "task_#{task_id}",
        name: document["name"].presence || filename,
        category: document.dig("metadata", "type").to_s.humanize.presence || "V2 task",
        capability: document["description"].presence || "No capability description supplied.",
        dependencies: Array(document["prerequisites"]),
        maturity: "Experimental V2 source example",
        source: "Main game JSON: missions_v2/tasks/#{filename}",
        notes: task_id == "venus_harvest_arrival_v2" ?
          "Source-backed arrival/offload example. Its atmospheric payload and mission assumptions remain subject to current game-design review." :
          "Source-backed experimental task example; not validated for production execution.",
        document: document,
        boundary: "This is a reusable task definition. It is not a configured mission run or evidence of live execution integration."
      }
    end

    source_ids = source_tasks.map { |task| task[:id] }
    unresolved_prerequisites = source_tasks.flat_map { |task| task[:dependencies] }.uniq - source_ids

    source_tasks + unresolved_prerequisites.map do |task_id|
      {
        id: task_id,
        name: task_id.to_s.delete_prefix("task_").tr("_", " ").humanize,
        category: "Referenced prerequisite",
        capability: "Referenced by a source task; no matching task document was found in the mounted V2 task directory.",
        dependencies: [],
        maturity: "Unresolved reference",
        source: "Referenced by missions_v2/tasks/*.json",
        notes: "This entry is shown to make the unresolved dependency visible. It is not a complete task definition.",
        boundary: "Do not infer a production-ready task definition from this reference alone."
      }
    end
  end

  def load_source_task_documents
    directory = GalaxyGame::Paths::MISSIONS_V2_TASKS_PATH
    return [] unless directory.directory?

    Dir.glob(directory.join("*.json").to_s).sort.filter_map do |file_path|
      filename = File.basename(file_path)
      begin
        document = JSON.parse(File.read(file_path))
        [filename, document] if document.is_a?(Hash)
      rescue JSON::ParserError, SystemCallError => error
        Rails.logger.warn("Skipping AI Manager task source #{file_path}: #{error.message}")
        nil
      end
    end
  end

  def mission_fixtures
    [
      {
        id: "venus-atmospheric-harvest",
        name: "Venus Atmospheric Harvest Run",
        objective: "Maintain a repeatable supply of Venus-atmosphere cargo for Luna settlement processing.",
        scope: "Venus ↔ Luna",
        repeatability: "Repeat when craft, propellant, launch opportunity, and receiving storage are ready",
        maturity: "Design example",
        source: "Owner-confirmed operational concept; task composition remains under review",
        tasks: [
          { name: "Prepare harvester and departure resources", role: "Dispatch readiness", status: "Illustrative task grouping" },
          { name: "Harvest current Venus atmospheric composition", role: "Atmospheric collection", status: "Illustrative task grouping" },
          { name: "Return to Luna with mixed cargo", role: "Transit and arrival", status: "Illustrative task grouping" },
          { name: "Offload into prepared receiving storage", role: "Arrival / offload", status: "Experimental V2 task example available" },
          { name: "Assess next run and repeat when conditions permit", role: "Turnaround", status: "AI Manager planning responsibility" }
        ]
      },
      {
        id: "luna-precursor",
        name: "Luna Precursor Mission Profile",
        objective: "Establish initial Luna infrastructure and prepare the settlement for follow-on operations.",
        scope: "Earth → Luna",
        repeatability: "Reusable profile pattern; not a repeated cargo run",
        maturity: "Experimental V2 profile example",
        source: "Main game: missions_v2/profiles/precursor_mission_profile_v1.json",
        tasks: [
          { name: "Precursor launch and arrival", role: "Initial deployment", status: "Profile phase example" },
          { name: "Landing pad and site infrastructure", role: "Site preparation", status: "Profile phase example" },
          { name: "Tank farm preparation", role: "Receiving infrastructure", status: "Profile phase example" },
          { name: "Venus harvester arrival", role: "Atmospheric supply", status: "References experimental V2 task" }
        ]
      }
    ]
  end
end
