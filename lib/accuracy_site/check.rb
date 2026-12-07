# frozen_string_literal: true

module AccuracySite
  class Check
    attr_reader :name, :description, :reference, :configuration, :results,
      :error

    def initialize(data)
      @name = data.fetch("name")
      @description = data.fetch("description")
      @reference = data.fetch("reference", {})
      @configuration = data.fetch("configuration", {})
      @results = data.fetch("results", [])
      @error = data["error"]
      @within_tolerance = data.fetch("within_tolerance", false)
    end

    def within_tolerance?
      @within_tolerance && error.nil?
    end

    def positions?
      quantity?("angle")
    end

    def illumination?
      quantity?("phase_angle")
    end

    def events?
      quantity?("time")
    end

    def result_for(body)
      results.find { it.fetch("body") == body }
    end

    def headline
      if positions? then "angle"
      elsif illumination? then "phase_angle"
      elsif events? then "time"
      end
    end

    def largest
      results.filter_map { it.dig("quantities", headline, "max") }.max
    end

    def unit
      results.first&.dig("quantities", headline, "unit")
    end

    def headline_within_tolerance?
      results.all? do |result|
        quantity = result.dig("quantities", headline)
        unmatched = result.fetch("missing", []) + result.fetch("extra", [])
        unmatched.empty? && (quantity["max"].nil? || quantity["max"] <= quantity["tolerance"])
      end
    end

    private

    def quantity?(name)
      results.any? { it.fetch("quantities").key?(name) }
    end
  end
end
