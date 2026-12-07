# frozen_string_literal: true

module AccuracySite
  class Report
    SCHEMA_VERSION = 1

    class UnsupportedSchema < StandardError; end

    attr_reader :checks

    def self.load(path)
      new(JSON.parse(File.read(path)))
    end

    def initialize(data)
      unless data["schema_version"] == SCHEMA_VERSION
        raise UnsupportedSchema,
          "Report schema #{data["schema_version"].inspect} is not supported, " \
          "this page reads schema #{SCHEMA_VERSION}"
      end

      @data = data
      @checks = data.fetch("checks").map { Check.new(it) }
    end

    def library
      subject.fetch("name")
    end

    def version
      subject.fetch("version")
    end

    def commit
      subject["commit"]
    end

    def dirty?
      subject["dirty"] == true
    end

    def ruby
      subject.fetch("ruby")
    end

    def dependencies
      subject.fetch("dependencies")
    end

    def generated_at
      Time.iso8601(@data.fetch("generated_at"))
    end

    def complete?
      @data["complete"] == true
    end

    def within_tolerance?
      checks.all?(&:within_tolerance?)
    end

    def ephemeris
      @data.fetch("ephemeris")
    end

    def reference
      @data.fetch("reference")
    end

    def position_checks
      checks.select(&:positions?)
    end

    def illumination_checks
      checks.select(&:illumination?)
    end

    def event_checks
      checks.select(&:events?)
    end

    def failed_checks
      checks.select(&:error)
    end

    def over_tolerance_checks
      checks.reject(&:error).reject(&:within_tolerance?)
    end

    def bodies
      position_checks.flat_map { |check| check.results.map { it["body"] } }.uniq
    end

    private

    def subject
      @data.fetch("subject")
    end
  end
end
