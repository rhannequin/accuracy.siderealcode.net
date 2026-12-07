# frozen_string_literal: true

require "minitest/test_task"
require "standard/rake"

Minitest::TestTask.create

desc "Build the pages into _site from the release reports, or from REPORT " \
  "(one or more paths separated by commas)"
task :build do
  require_relative "lib/accuracy_site"

  paths = ENV.fetch("REPORT", "").split(",").map(&:strip).reject(&:empty?)
  reports = if paths.any?
    paths.map { AccuracySite::Report.load(it) }
  else
    AccuracySite::Library.all.flat_map do |library|
      release_reports = AccuracySite::ReleaseReports.new(
        directory: "data/#{library.name}",
        repository: library.repository
      )
      release_reports.fetch
      release_reports.all
    end
  end

  if reports.any?
    AccuracySite::Site.build(reports, "_site")
    puts "Built #{reports.size} report(s) into _site"
  else
    FileUtils.rm_rf("_site")
    puts "No release has an accuracy report yet, nothing to build"
  end
end

task default: %i[test standard]
