# frozen_string_literal: true

module AccuracySite
  class Page
    include ERB::Util

    TEMPLATES = File.join(ROOT, "templates")
    LAYOUT = File.join(TEMPLATES, "layout.html.erb")
    PROVENANCE = File.join(TEMPLATES, "_provenance.html.erb")
    SOURCE = File.join(TEMPLATES, "_source.html.erb")
    URL = "https://accuracy.siderealcode.net"
    LICENCE_URL = "https://www.etalab.gouv.fr/licence-ouverte-open-licence/"
    AUTHOR_URL = "https://rhannequ.in/"

    attr_reader :history, :report, :locale, :library, :libraries

    def initialize(history, locale: Locale.new("en"), libraries: [history.library])
      @history = history
      @report = history.latest
      @library = history.library
      @locale = locale
      @libraries = libraries
    end

    def render
      @content = template(File.join(TEMPLATES, body_template)).result(binding)
      template(LAYOUT).result(binding)
    end

    def page_path
      library.path(locale)
    end

    private

    def template(path)
      ERB.new(File.read(path), trim_mode: "-")
    end

    def body_template
      library.astronoby? ? "astronoby.html.erb" : "library.html.erb"
    end

    def provenance(check)
      template(PROVENANCE).result(binding)
    end

    def source(value)
      template(SOURCE).result(binding)
    end

    def t(key, **values)
      locale.t(key, escape: method(:h), **values)
    end

    def link(text, url)
      %(<a href="#{h url}">#{h text}</a>)
    end

    def url_for(other)
      "#{URL}#{library.path(other)}"
    end

    def asset(path)
      "../" * (page_path.count("/") - 1) + path
    end

    def href_for(other)
      asset(library.path(other).delete_prefix("/"))
    end

    def library_href(other)
      href = asset(other.path(locale).delete_prefix("/"))
      href.empty? ? "./" : href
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
      return "#{library.url}/tree/#{tree}/#{File.dirname(path)}" if path.include?("*")

      "#{library.url}/blob/#{tree}/#{path}"
    end

    def commit_url
      "#{library.url}/commit/#{report.commit}"
    end

    def release_url(version = report.version)
      "#{library.url}/releases/tag/v#{version}"
    end

    def of_library
      h(locale.t("libraries.#{library.name}.of"))
    end

    def quantity_name(name)
      h(locale.quantity(name))
    end

    def tolerances(values)
      return t("library.varies") if values.size > 1
      return "" if values.first.nil?

      tolerance(values.first)
    end

    def url?(value)
      value.is_a?(String) && value.match?(%r{\Ahttps?://})
    end

    def history_cell(cell)
      return "" unless cell
      return t("history.failed") if cell.failed

      figure(cell.value)
    end

    def history_label(row)
      label = check_name(row.check)
      return label if library.astronoby? || row.quantity.nil?

      "#{label}, #{quantity_name(row.quantity)}"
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
      check.configuration.reject { |_key, value| value.nil? }
        .map { |key, value| "#{key}=#{value}" }.join(", ")
    end
  end
end
