# frozen_string_literal: true

module AccuracySite
  class Locale
    DIRECTORY = File.join(ROOT, "locales")
    CODES = %w[en fr].freeze
    SOURCE = "en"
    PLACEHOLDER = /%\{(\w+)\}/

    class MissingTranslation < KeyError; end

    attr_reader :code

    def self.all
      CODES.map { new(it) }
    end

    def initialize(code)
      @code = code
      @strings = YAML.load_file(File.join(DIRECTORY, "#{code}.yml"))
    end

    def t(key, escape: nil, **values)
      string = key.split(".").reduce(@strings) { |strings, part| strings.fetch(part) }
      string = escape.call(string) if escape
      string.gsub(PLACEHOLDER) { values.fetch(it[2..-2].to_sym).to_s }
    end

    def name
      t("name")
    end

    def path
      t("path")
    end

    def body(name)
      translate("bodies", name) { name }
    end

    def check(check)
      translate("checks", check.name) { check.description }
    end

    def quantity(name)
      translate("quantities", name) { name.tr("_", " ").capitalize }
    end

    def event(name)
      translate("event_names", name) do
        name.gsub(/(?<=[a-z])(?=[A-Z])/, " ").capitalize
      end
    end

    def date(time)
      time = time.utc
      month = @strings.fetch("months").fetch(time.month - 1)
      day = (time.day == 1) ? @strings.fetch("first_day", "1") : time.day
      t("date", day: day, month: month, year: time.year)
    end

    def figure(value)
      return t("not_available") if value.nil?

      Figure.format(value, **separators)
    end

    def exact(value)
      return t("not_available") if value.nil?

      Figure.exact(value, **separators)
    end

    def count(value)
      Figure.count(value, thousands_separator: t("thousands_separator"))
    end

    private

    def translate(group, name, &source)
      @strings.fetch(group).fetch(name) do
        raise MissingTranslation, "No #{code} translation for #{group}.#{name}" unless code == SOURCE

        source.call
      end
    end

    def separators
      {
        decimal_separator: t("decimal_separator"),
        thousands_separator: t("thousands_separator")
      }
    end
  end
end
