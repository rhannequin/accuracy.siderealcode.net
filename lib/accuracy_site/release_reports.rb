# frozen_string_literal: true

module AccuracySite
  class ReleaseReports
    ASSET = "accuracy-report.json"

    def self.releases_url(repository)
      "https://api.github.com/repos/#{repository}/releases?per_page=100"
    end

    def initialize(directory:, repository:, github: GitHub.new)
      @directory = directory
      @repository = repository
      @github = github
    end

    def fetch
      FileUtils.rm_rf(@directory)
      FileUtils.mkdir_p(@directory)

      JSON.parse(@github.get(self.class.releases_url(@repository))).each do |release|
        asset = release.fetch("assets").find { it.fetch("name") == ASSET }
        next unless asset

        path = File.join(@directory, "#{release.fetch("tag_name")}.json")
        File.write(path, @github.get(asset.fetch("browser_download_url")))
      end
    end

    def all
      Dir[File.join(@directory, "*.json")].map { Report.load(it) }
    end
  end
end
