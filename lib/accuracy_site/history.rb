# frozen_string_literal: true

module AccuracySite
  class History
    Cell = Data.define(:value, :within_tolerance, :failed)

    attr_reader :reports

    def initialize(reports)
      @reports = reports
        .sort_by { [Gem::Version.new(it.version), it.generated_at] }
        .reverse
    end

    def latest
      reports.first
    end

    def checks
      reports.flat_map(&:checks)
        .group_by(&:name)
        .map { |_name, checks| checks.find { !it.error } || checks.first }
    end

    def cell(check, report)
      found = report.checks.find { it.name == check.name }
      return unless found
      return Cell.new(value: nil, within_tolerance: false, failed: true) if found.error

      Cell.new(
        value: found.largest,
        within_tolerance: found.headline_within_tolerance?,
        failed: false
      )
    end
  end
end
