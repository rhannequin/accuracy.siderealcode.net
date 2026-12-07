# frozen_string_literal: true

require_relative "test_helper"

class TestReport < Minitest::Test
  def test_reads_the_subject_and_sorts_the_checks
    report = AccuracySite::Report.load(FIXTURE_REPORT)

    assert_equal "astronoby", report.library
    assert_equal 9, report.position_checks.size
    assert_equal ["illumination"], report.illumination_checks.map(&:name)
    assert_equal 8, report.event_checks.size
    assert_equal "Sun", report.bodies.first
  end

  def test_rejects_an_unknown_schema
    data = JSON.parse(File.read(FIXTURE_REPORT)).merge("schema_version" => 2)

    assert_raises(AccuracySite::Report::UnsupportedSchema) { AccuracySite::Report.new(data) }
  end

  def test_keeps_checks_that_raised_apart
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["checks"] << {
      "name" => "seasons",
      "description" => "Equinoxes and solstices",
      "error" => "RuntimeError: boom"
    }
    report = AccuracySite::Report.new(data)

    assert_equal ["seasons"], report.failed_checks.map(&:name)
    refute report.within_tolerance?
  end
end
