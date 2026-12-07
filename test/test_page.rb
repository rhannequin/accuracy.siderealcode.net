# frozen_string_literal: true

require_relative "test_helper"

class TestPage < Minitest::Test
  def test_renders_the_version_the_credit_and_the_reproduction_steps
    report = AccuracySite::Report.load(FIXTURE_REPORT)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, "Astronoby #{report.version}"
    assert_includes html, "Licence Ouverte 2.0"
    assert_includes html, "git checkout #{report.commit}"
    assert_includes html, "accuracy/fixtures/geometric.csv"
  end

  def test_escapes_text_from_the_report
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["checks"].first["description"] = "<script>alert(1)</script>"
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    refute_includes html, "<script>alert(1)</script>"
    assert_includes html, "&lt;script&gt;"
  end

  def test_marks_results_over_tolerance
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["checks"].first["results"].first["within_tolerance"] = false
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, %(class="over")
  end

  def test_marks_a_summary_cell_over_when_a_quantity_it_does_not_show_is_over
    data = JSON.parse(File.read(FIXTURE_REPORT))
    result = data["checks"].first["results"].first
    result["within_tolerance"] = false
    result["quantities"]["range"]["max"] = 1_000.0
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, %(class="number over")
  end

  def test_links_only_to_web_addresses
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["reference"]["url"] = "javascript:alert(1)"
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    refute_includes html, "javascript:"
  end

  def test_escapes_paths_from_the_report_in_links
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["checks"].first["reference"]["fixture"] = %(a.csv" onclick="alert(1))
    data["subject"]["commit"] = %(abc" onclick="alert(1))
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    refute_includes html, %(" onclick=")
  end

  def test_says_which_checks_are_over_tolerance_or_could_not_run
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["checks"].first["within_tolerance"] = false
    data["checks"] << {
      "name" => "seasons",
      "description" => "Equinoxes and solstices",
      "error" => "RuntimeError: boom"
    }
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, "1 check is over its tolerance, and 1 check could not run."
  end

  def test_does_not_call_a_partial_report_over_tolerance
    data = JSON.parse(File.read(FIXTURE_REPORT)).merge("complete" => false)
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, "every check that ran is within its tolerance."
    assert_includes html, "does not cover every check"
  end

  def test_names_dependencies_that_were_not_loaded
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["subject"]["dependencies"]["horologium"] = nil
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, "<dd>not loaded</dd>"
  end

  def test_renders_every_sentence_in_french
    report = AccuracySite::Report.load(FIXTURE_REPORT)

    html = AccuracySite::Page.new(AccuracySite::History.new([report]), locale: AccuracySite::Locale.new("fr")).render

    assert_includes html, %(<html lang="fr">)
    assert_includes html, "Précision d&#39;Astronoby"
    assert_includes html, "Équinoxe de printemps"
    assert_includes html, "Observatoire de Paris"
    assert_includes html, %(href="../" hreflang="en")
  end

  def test_renders_the_page_of_another_library
    report = AccuracySite::Report.load(FIXTURE_LIBRARY_REPORTS.fetch("ephem"))

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, "<h1>Accuracy of Ephem</h1>"
    assert_includes html, "Mercury barycentre"
    assert_includes html, "cd ruby-ephem"
    assert_includes html, "bundle exec rake validate_accuracy:all"
    assert_includes html, "https://github.com/rhannequin/ruby-ephem/tree/#{report.commit}/lib/ephem/tasks/data"
    refute_includes html, "Opale"
    refute_includes html, "RMS tolerance"
  end

  def test_renders_the_sources_of_another_library_in_french
    report = AccuracySite::Report.load(FIXTURE_LIBRARY_REPORTS.fetch("iers"))

    html = AccuracySite::Page.new(AccuracySite::History.new([report]), locale: AccuracySite::Locale.new("fr")).render

    assert_includes html, "Précision d&#39;iers"
    assert_includes html, "Interpolation linéaire de C04"
    assert_includes html, "Tolérance RMS"
    assert_includes html, %(<a href="https://hpiers.obspm.fr/iers/eop/eopc04/eopc04.1962-now">)
    assert_includes html, "<code>interpolation=linear</code>"
    refute_includes html, report.checks.first.description
  end

  def test_lists_arrays_of_reference_data
    data = JSON.parse(File.read(FIXTURE_LIBRARY_REPORTS.fetch("iers")))
    data["checks"].first["reference"]["source"] = {"files" => ["a.csv", "b.csv"]}
    report = AccuracySite::Report.new(data)

    html = AccuracySite::Page.new(AccuracySite::History.new([report])).render

    assert_includes html, "<li>a.csv</li>"
    refute_includes html, "[&quot;a.csv&quot;"
  end
end
