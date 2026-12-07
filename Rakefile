# frozen_string_literal: true

require "minitest/test_task"
require "standard/rake"

Minitest::TestTask.create

desc "Build the page into _site from the latest release report, or from REPORT"
task :build do
  require_relative "lib/accuracy_site"

  report = if ENV["REPORT"]
    AccuracySite::Report.load(ENV["REPORT"])
  else
    reports = AccuracySite::ReleaseReports.new(directory: "data/astronoby")
    reports.fetch
    reports.latest
  end

  if report
    AccuracySite::Site.build(report, "_site")
    puts "Built Astronoby #{report.version} into _site"
  else
    FileUtils.rm_rf("_site")
    puts "No release of #{AccuracySite::ReleaseReports::REPOSITORY} " \
      "has an accuracy report yet, nothing to build"
  end
end

task default: %i[test standard]
