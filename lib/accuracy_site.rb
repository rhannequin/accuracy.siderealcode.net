# frozen_string_literal: true

require "erb"
require "fileutils"
require "json"
require "net/http"
require "time"
require "yaml"

module AccuracySite
  ROOT = File.expand_path("..", __dir__)
end

require_relative "accuracy_site/figure"
require_relative "accuracy_site/locale"
require_relative "accuracy_site/library"
require_relative "accuracy_site/check"
require_relative "accuracy_site/report"
require_relative "accuracy_site/history"
require_relative "accuracy_site/github"
require_relative "accuracy_site/release_reports"
require_relative "accuracy_site/page"
require_relative "accuracy_site/site"
