# frozen_string_literal: true

module AccuracySite
  class ReleaseReports
    REPOSITORY = "rhannequin/astronoby"
    ASSET = "accuracy-report.json"
    RELEASES_URL = "https://api.github.com/repos/#{REPOSITORY}/releases?per_page=100"

    def initialize(directory:, github: GitHub.new)
      @directory = directory
      @github = github
    end

    def fetch
      FileUtils.rm_rf(@directory)
      FileUtils.mkdir_p(@directory)

      JSON.parse(@github.get(RELEASES_URL)).each do |release|
        asset = release.fetch("assets").find { it.fetch("name") == ASSET }
        next unless asset

        path = File.join(@directory, "#{release.fetch("tag_name")}.json")
        File.write(path, @github.get(asset.fetch("browser_download_url")))
      end
    end

    def all
      Dir[File.join(@directory, "*.json")].map { Report.load(it) }
    end

    def latest
      all.max_by { Gem::Version.new(it.version) }
    end
  end
end
