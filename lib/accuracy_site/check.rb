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

    def quantity_names
      results.flat_map { it.fetch("quantities").keys }.uniq
    end

    def quantities(name)
      results.filter_map { it.dig("quantities", name) }
    end

    def largest(name = headline)
      largest_of(name, "max")
    end

    def largest_of(name, statistic)
      quantities(name).filter_map { it[statistic] }.max
    end

    def unit(name = headline)
      quantities(name).first&.[]("unit")
    end

    def tolerances(name)
      quantities(name).map { it["tolerance"] }.uniq
    end

    def rms_tolerances(name)
      quantities(name).map { it["rms_tolerance"] }.uniq
    end

    def rms_tolerances?
      quantity_names.any? { rms_tolerances(it).compact.any? }
    end

    def per_component?
      results.any? { it.fetch("quantities").values.any? { it["per_component"] } }
    end

    def bodies?
      results.any? { it.key?("body") }
    end

    def quantity_within_tolerance?(name = headline)
      results.all? do |result|
        quantity = result.dig("quantities", name)
        unmatched = result.fetch("missing", []) + result.fetch("extra", [])
        unmatched.empty? && (quantity.nil? || Check.within?(quantity))
      end
    end

    def self.within?(quantity)
      max, rms = quantity.values_at("max", "rms")
      (max.nil? || max <= quantity["tolerance"]) &&
        (quantity["rms_tolerance"].nil? || rms.nil? || rms <= quantity["rms_tolerance"])
    end

    private

    def quantity?(name)
      results.any? { it.fetch("quantities").key?(name) }
    end
  end
end
