# frozen_string_literal: true

module AccuracySite
  class History
    Row = Data.define(:check, :quantity) do
      def unit
        quantity && check.unit(quantity)
      end
    end

    Cell = Data.define(:value, :within_tolerance, :failed)

    attr_reader :reports, :library

    def initialize(reports, library: Library.find(reports.first.library))
      @library = library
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

    def rows
      checks.flat_map do |check|
        quantities = check.error ? [nil] : library.history_quantities(copies(check))
        quantities.map { Row.new(check: check, quantity: it) }
      end
    end

    def cell(row, report)
      found = report.checks.find { it.name == row.check.name }
      return unless found
      return Cell.new(value: nil, within_tolerance: false, failed: true) if found.error
      return Cell.new(value: nil, within_tolerance: true, failed: false) if row.quantity.nil?
      return if found.quantities(row.quantity).empty?

      Cell.new(
        value: found.largest(row.quantity),
        within_tolerance: within_tolerance?(found, row.quantity),
        failed: false
      )
    end

    private

    def within_tolerance?(check, quantity)
      return false if library.astronoby? && !check.within_tolerance?

      check.quantity_within_tolerance?(quantity)
    end

    def copies(check)
      reports.flat_map(&:checks).select { it.name == check.name && !it.error }
    end
  end
end
