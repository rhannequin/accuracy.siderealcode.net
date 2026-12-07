# frozen_string_literal: true

require_relative "test_helper"

class TestLocale < Minitest::Test
  NAMES = %w[bodies checks event_names quantities].freeze
  FRENCH_ONLY = %w[first_day].freeze

  def test_every_locale_has_the_same_sentences
    english, french = %w[en fr].map do |code|
      YAML.load_file(File.join(AccuracySite::Locale::DIRECTORY, "#{code}.yml"))
    end

    assert_equal keys(english.except(*NAMES)),
      keys(french.except(*NAMES, *FRENCH_ONLY))
  end

  def test_names_every_check_body_and_event_of_the_report_in_french
    report = AccuracySite::Report.load(FIXTURE_REPORT)
    strings = YAML.load_file(File.join(AccuracySite::Locale::DIRECTORY, "fr.yml"))
    events = report.event_checks.flat_map { |check| check.results.map { it["event"] } }
    bodies = report.checks.flat_map { |check| check.results.map { it["body"] } }

    assert_empty report.checks.map(&:name) - strings.fetch("checks").keys
    assert_empty events.uniq - strings.fetch("event_names").keys
    assert_empty bodies.uniq - strings.fetch("bodies").keys
  end

  def test_names_every_check_body_and_quantity_of_the_other_libraries_in_french
    strings = YAML.load_file(File.join(AccuracySite::Locale::DIRECTORY, "fr.yml"))

    FIXTURE_LIBRARY_REPORTS.each_value do |path|
      report = AccuracySite::Report.load(path)
      bodies = report.checks.flat_map { |check| check.results.filter_map { it["body"] } }
      quantities = report.checks.flat_map(&:quantity_names)

      assert_empty report.checks.map(&:name) - strings.fetch("checks").keys
      assert_empty bodies.uniq - strings.fetch("bodies").keys
      assert_empty quantities.uniq - strings.fetch("quantities").keys
    end
  end

  def test_writes_numbers_the_french_way
    locale = AccuracySite::Locale.new("fr")

    assert_equal "0,77", locale.figure(0.7712)
    assert_equal "5,0×10⁻⁴", locale.figure(0.000499575)
    assert_equal "0,00051", locale.exact(0.00051)
    assert_equal "1 893", locale.count(1893)
    assert_equal "1 893", locale.figure(1893.2)
    assert_equal "n.d.", locale.figure(nil)
  end

  def test_writes_dates_in_words
    assert_equal "1er décembre 2026",
      AccuracySite::Locale.new("fr").date(Time.utc(2026, 12, 1))
    assert_equal "6 December 2026",
      AccuracySite::Locale.new("en").date(Time.utc(2026, 12, 6))
  end

  def test_falls_back_to_the_report_in_english_only
    check = AccuracySite::Check.new(
      "name" => "solar_eclipses",
      "description" => "Solar eclipses"
    )
    english = AccuracySite::Locale.new("en")

    assert_equal "Solar eclipses", english.check(check)
    assert_equal "Upper limb", english.event("upperLimb")
    assert_equal "Pluto", english.body("Pluto")
    assert_raises(AccuracySite::Locale::MissingTranslation) do
      AccuracySite::Locale.new("fr").check(check)
    end
  end

  def test_interpolates_values_without_reading_them_as_formats
    locale = AccuracySite::Locale.new("en")

    assert_equal "100 %, measured on 6 December 2026:",
      locale.t("measured", release: "100 %", date: "6 December 2026")
  end

  private

  def keys(hash, prefix = nil)
    hash.flat_map do |key, value|
      path = [prefix, key].compact.join(".")
      value.is_a?(Hash) ? keys(value, path) : [path]
    end.sort
  end
end
