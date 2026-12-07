# frozen_string_literal: true

require_relative "test_helper"

class TestHistory < Minitest::Test
  def test_puts_the_newest_release_first
    history = AccuracySite::History.new(
      %w[0.13.0 0.9.0 0.13.1].map { report_for(version: it) }
    )

    assert_equal %w[0.13.1 0.13.0 0.9.0], history.reports.map(&:version)
    assert_equal "0.13.1", history.latest.version
  end

  def test_gives_the_largest_difference_of_a_check_in_a_release
    report = report_for(version: "0.13.0")
    history = AccuracySite::History.new([report])
    horizontal = history.rows.find { it.check.name == "horizontal" }

    cell = history.cell(horizontal, report)

    assert_in_delta 9.3, cell.value, 0.05
    assert_equal "mas", horizontal.unit
    assert cell.within_tolerance
    refute cell.failed
  end

  def test_leaves_a_check_out_of_releases_that_did_not_have_it
    older = report_for(version: "0.13.0") do |data|
      data["checks"].reject! { it["name"] == "seasons" }
    end
    newer = report_for(version: "0.14.0")
    history = AccuracySite::History.new([older, newer])
    seasons = history.rows.find { it.check.name == "seasons" }

    assert_includes history.checks.map(&:name), "seasons"
    assert_nil history.cell(seasons, older)
  end

  def test_shows_a_check_that_raised_as_failed
    newer = report_for(version: "0.14.0") do |data|
      seasons = data["checks"].find { it["name"] == "seasons" }
      seasons.replace(
        "name" => "seasons",
        "description" => "Equinoxes and solstices",
        "error" => "RuntimeError: boom"
      )
    end
    older = report_for(version: "0.13.0")
    history = AccuracySite::History.new([older, newer])
    seasons = history.rows.find { it.check.name == "seasons" }

    cell = history.cell(seasons, newer)

    assert cell.failed
    refute cell.within_tolerance
  end

  def test_keeps_a_check_that_failed_in_every_release
    report = report_for(version: "0.14.0") do |data|
      seasons = data["checks"].find { it["name"] == "seasons" }
      seasons.replace(
        "name" => "seasons",
        "description" => "Equinoxes and solstices",
        "error" => "RuntimeError: boom"
      )
    end
    history = AccuracySite::History.new([report])

    html = AccuracySite::Page.new(history).render

    assert_includes history.checks.map(&:name), "seasons"
    assert_includes html, "<th scope=\"row\">Equinoxes and solstices</th>"
  end

  def test_writes_n_a_for_a_check_without_statistics
    report = report_for(version: "0.14.0") do |data|
      eclipses = data["checks"].find { it["name"] == "lunar_eclipses" }
      eclipses["results"].each { it["quantities"]["time"].merge!("max" => nil) }
    end
    history = AccuracySite::History.new([report])
    eclipses = history.rows.find { it.check.name == "lunar_eclipses" }

    cell = history.cell(eclipses, report)
    html = AccuracySite::Page.new(history).render

    assert_nil cell.value
    refute cell.failed
    refute_includes html, ">error<"
  end

  def test_colours_a_cell_over_when_a_quantity_it_does_not_show_is_over
    report = report_for(version: "0.14.0") do |data|
      horizontal = data["checks"].find { it["name"] == "horizontal" }
      horizontal["within_tolerance"] = false
      horizontal["results"].first["quantities"]["range"]["max"] = 1_000.0
    end
    history = AccuracySite::History.new([report])
    horizontal = history.rows.find { it.check.name == "horizontal" }

    refute history.cell(horizontal, report).within_tolerance
  end

  def test_colours_a_cell_with_unmatched_events
    report = report_for(version: "0.14.0") do |data|
      seasons = data["checks"].find { it["name"] == "seasons" }
      seasons["results"].first["missing"] = [{"time" => "2030-03-20T13:52:00.0Z", "observer" => nil}]
    end
    history = AccuracySite::History.new([report])
    seasons = history.rows.find { it.check.name == "seasons" }

    refute history.cell(seasons, report).within_tolerance
  end

  def test_takes_the_newest_report_of_a_version_as_the_latest
    older = report_for(version: "0.14.0") { it["generated_at"] = "2026-12-01T00:00:00Z" }
    newer = report_for(version: "0.14.0") do |data|
      data["generated_at"] = "2026-12-07T00:00:00Z"
      data["subject"]["commit"] = "abcdef0"
    end

    assert_equal "abcdef0", AccuracySite::History.new([newer, older]).latest.commit
    assert_equal "abcdef0", AccuracySite::History.new([older, newer]).latest.commit
  end

  def test_links_only_checks_detailed_on_the_page
    older = report_for(version: "0.13.0")
    newer = report_for(version: "0.14.0") do |data|
      data["checks"].reject! { it["name"] == "seasons" }
    end

    html = AccuracySite::Page.new(AccuracySite::History.new([older, newer])).render

    refute_includes html, %(href="#seasons")
  end

  def test_renders_one_column_per_release
    history = AccuracySite::History.new(
      %w[0.13.0 0.14.0].map { report_for(version: it) }
    )

    html = AccuracySite::Page.new(history).render

    assert_includes html, %(<a href="https://github.com/rhannequin/astronoby/releases/tag/v0.14.0">0.14.0</a>)
    assert_includes html, %(<a href="https://github.com/rhannequin/astronoby/releases/tag/v0.13.0">0.13.0</a>)
  end

  def test_gives_one_row_per_quantity_for_the_other_libraries
    report = AccuracySite::Report.load(FIXTURE_LIBRARY_REPORTS.fetch("iers"))
    history = AccuracySite::History.new([report])
    linear = history.rows.select { it.check.name == "c04_interpolation_linear" }

    cell = history.cell(linear.first, report)

    assert_equal %w[ut1_utc x y], linear.map(&:quantity)
    assert_equal "µs", linear.first.unit
    assert_in_delta 46, cell.value, 1
    assert cell.within_tolerance
  end

  def test_colours_a_cell_over_its_rms_tolerance
    report = AccuracySite::Report.load(FIXTURE_LIBRARY_REPORTS.fetch("iers"))
    report.checks.first.results.first["quantities"]["ut1_utc"]["rms"] = 1_000.0
    history = AccuracySite::History.new([report])
    row = history.rows.first

    refute history.cell(row, report).within_tolerance
  end

  def test_keeps_the_quantities_of_older_releases
    older = AccuracySite::Report.load(FIXTURE_LIBRARY_REPORTS.fetch("horologium"))
    data = JSON.parse(File.read(FIXTURE_LIBRARY_REPORTS.fetch("horologium")))
    data["subject"]["version"] = "0.3.0"
    model = data["checks"].find { it["name"] == "barycentric_model" }
    quantities = model["results"].first["quantities"]
    quantities["tdb_minus_tt_full"] = quantities.delete("tdb_minus_tt_1900_2100")
    history = AccuracySite::History.new([older, AccuracySite::Report.new(data)])

    names = history.rows.select { it.check.name == "barycentric_model" }.map(&:quantity)

    assert_equal %w[tdb_minus_tt_2000_2050 tdb_minus_tt_full tdb_minus_tt_1900_2100], names
  end

  def test_keeps_a_row_for_a_check_without_results
    data = JSON.parse(File.read(FIXTURE_LIBRARY_REPORTS.fetch("iers")))
    data["checks"].first["results"] = []
    report = AccuracySite::Report.new(data)
    history = AccuracySite::History.new([report])
    row = history.rows.first

    cell = history.cell(row, report)

    assert_nil row.quantity
    assert_nil cell.value
    refute cell.failed
  end

  private

  def report_for(version:)
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["subject"]["version"] = version
    yield data if block_given?
    AccuracySite::Report.new(data)
  end
end
