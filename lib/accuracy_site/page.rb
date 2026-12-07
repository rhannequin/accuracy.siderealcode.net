# frozen_string_literal: true

module AccuracySite
  class Page
    include ERB::Util

    TEMPLATE = File.join(ROOT, "templates", "index.html.erb")
    PROVENANCE = File.join(ROOT, "templates", "_provenance.html.erb")
    URL = "https://accuracy.siderealcode.net"
    REPOSITORY_URL = "https://github.com/rhannequin/astronoby"
    LICENCE_URL = "https://www.etalab.gouv.fr/licence-ouverte-open-licence/"
    AUTHOR_URL = "https://rhannequ.in/"

    attr_reader :history, :report, :locale

    def initialize(history, locale: Locale.new("en"))
      @history = history
      @report = history.latest
      @locale = locale
    end

    def render
      template(TEMPLATE).result(binding)
    end

    private

    def template(path)
      ERB.new(File.read(path), trim_mode: "-")
    end

    def provenance(check)
      template(PROVENANCE).result(binding)
    end

    def t(key, **values)
      locale.t(key, escape: method(:h), **values)
    end

    def link(text, url)
      %(<a href="#{h url}">#{h text}</a>)
    end

    def url_for(other)
      "#{URL}#{other.path}"
    end

    def asset(path)
      "#{locale.root}#{path}"
    end

    def href_for(other)
      asset(other.path.delete_prefix("/"))
    end

    def other_locales
      Locale.all.reject { it.code == locale.code }
    end

    def figure(value)
      h(locale.figure(value))
    end

    def tolerance(value)
      h(locale.exact(value))
    end

    def count(value)
      h(locale.count(value))
    end

    def body_name(name)
      h(locale.body(name))
    end

    def check_name(check)
      h(locale.check(check))
    end

    def event_name(name)
      h(locale.event(name))
    end

    def tree
      report.commit || "v#{report.version}"
    end

    def source_url(path)
      "#{REPOSITORY_URL}/blob/#{tree}/#{path}"
    end

    def commit_url
      "#{REPOSITORY_URL}/commit/#{report.commit}"
    end

    def release_url(version = report.version)
      "#{REPOSITORY_URL}/releases/tag/v#{version}"
    end

    def history_cell(cell)
      return "" unless cell
      return t("history.failed") if cell.failed

      figure(cell.value)
    end

    def detailed?(check)
      report.checks.any? { it.name == check.name && !it.error }
    end

    def docs_url
      source_url("docs/accuracy.md")
    end

    def date(time)
      h(locale.date(time))
    end

    def status(within_tolerance)
      within_tolerance ? "within" : "over"
    end

    def angle_status(result)
      angle = result.dig("quantities", "angle")
      status(angle["max"].nil? || angle["max"] <= angle["tolerance"])
    end

    def verdict
      over = report.over_tolerance_checks.size
      failed = report.failed_checks.size

      if over.zero? && failed.zero?
        return t(report.complete? ? "verdict.all_within" : "verdict.all_ran_within")
      end

      [
        (counted("verdict.over", over) if over.positive?),
        (counted("verdict.failed", failed) if failed.positive?)
      ].compact.join(t("verdict.joiner")) + "."
    end

    def counted(key, number)
      (number == 1) ? t("#{key}_one") : t("#{key}_other", count: number)
    end

    def configuration(check)
      check.configuration.map { |key, value| "#{key}=#{value}" }.join(", ")
    end
  end
end
