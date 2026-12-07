# frozen_string_literal: true

module AccuracySite
  class Library < Data.define(:name, :title, :repository, :directory, :command)
    class Unknown < KeyError; end

    def self.all
      ALL
    end

    def self.find(name)
      all.find { it.name == name } || raise(Unknown, "No page for the library #{name.inspect}")
    end

    def astronoby?
      name == "astronoby"
    end

    def url
      "https://github.com/#{repository}"
    end

    def clone_directory
      repository.split("/").last
    end

    def path(locale)
      "#{locale.path}#{directory}"
    end

    def history_quantities(checks)
      names = astronoby? ? [checks.first.headline] : checks.flat_map(&:quantity_names).uniq
      names.compact.empty? ? [nil] : names.compact
    end
  end

  Library::ALL = [
    Library.new(
      name: "astronoby",
      title: "Astronoby",
      repository: "rhannequin/astronoby",
      directory: "",
      command: "bundle exec rake accuracy:compare"
    ),
    Library.new(
      name: "ephem",
      title: "Ephem",
      repository: "rhannequin/ruby-ephem",
      directory: "ephem/",
      command: "bundle exec rake validate_accuracy:all"
    ),
    Library.new(
      name: "iers",
      title: "iers",
      repository: "rhannequin/iers",
      directory: "iers/",
      command: "bundle exec rake accuracy:compare"
    ),
    Library.new(
      name: "horologium",
      title: "Horologium",
      repository: "rhannequin/horologium",
      directory: "horologium/",
      command: "bundle exec rake accuracy:compare"
    )
  ].freeze
end
