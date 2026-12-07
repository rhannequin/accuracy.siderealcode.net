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
end
