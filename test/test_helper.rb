# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/accuracy_site"

FIXTURE_REPORT = File.expand_path("fixtures/report.json", __dir__)
FIXTURE_LIBRARY_REPORTS = %w[ephem iers horologium].to_h do |name|
  [name, File.expand_path("fixtures/#{name}.json", __dir__)]
end
