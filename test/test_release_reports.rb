# frozen_string_literal: true

require "tmpdir"
require_relative "test_helper"

class TestReleaseReports < Minitest::Test
  FakeGitHub = Struct.new(:responses) do
    def get(url)
      responses.fetch(url)
    end
  end

  def test_downloads_the_report_of_each_release_that_has_one
    report = File.read(FIXTURE_REPORT)
    releases = [
      {
        "tag_name" => "v0.13.0",
        "assets" => [
          {"name" => "accuracy-report.json", "browser_download_url" => "https://example.test/v0.13.0"}
        ]
      },
      {"tag_name" => "v0.12.0", "assets" => []}
    ]
    github = FakeGitHub.new({
      AccuracySite::ReleaseReports.releases_url("rhannequin/astronoby") => JSON.generate(releases),
      "https://example.test/v0.13.0" => report
    })

    Dir.mktmpdir do |directory|
      AccuracySite::ReleaseReports.new(directory: directory, repository: "rhannequin/astronoby", github: github).fetch

      assert_equal ["v0.13.0.json"], Dir.children(directory)
      assert_equal report, File.read(File.join(directory, "v0.13.0.json"))
    end
  end

  def test_replaces_reports_downloaded_before
    github = FakeGitHub.new({AccuracySite::ReleaseReports.releases_url("rhannequin/astronoby") => "[]"})

    Dir.mktmpdir do |directory|
      File.write(File.join(directory, "v0.12.0.json"), "stale")

      AccuracySite::ReleaseReports.new(directory: directory, repository: "rhannequin/astronoby", github: github).fetch

      assert_empty Dir.children(directory)
    end
  end

  def test_reads_every_downloaded_report
    data = JSON.parse(File.read(FIXTURE_REPORT))

    Dir.mktmpdir do |directory|
      %w[0.9.0 0.13.0].each do |version|
        data["subject"]["version"] = version
        File.write(File.join(directory, "v#{version}.json"), JSON.generate(data))
      end
      reports = AccuracySite::ReleaseReports.new(directory: directory, repository: "rhannequin/astronoby", github: nil)

      assert_equal %w[0.13.0 0.9.0].sort, reports.all.map(&:version).sort
    end
  end

  def test_has_no_report_before_the_first_one
    Dir.mktmpdir do |directory|
      reports = AccuracySite::ReleaseReports.new(directory: directory, repository: "rhannequin/astronoby", github: nil)

      assert_empty reports.all
    end
  end
end
