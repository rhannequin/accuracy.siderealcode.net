# frozen_string_literal: true

module AccuracySite
  module Site
    PUBLIC = File.join(ROOT, "public")

    def self.build(reports, directory)
      histories = reports.group_by(&:library).map do |name, library_reports|
        History.new(library_reports, library: Library.find(name))
      end
      histories.sort_by! { Library.all.index(it.library) }
      libraries = histories.map(&:library)

      FileUtils.rm_rf(directory)
      FileUtils.mkdir_p(directory)
      FileUtils.cp_r(Dir[File.join(PUBLIC, "*")], directory)

      histories.product(Locale.all).each do |history, locale|
        path = File.join(directory, history.library.path(locale), "index.html")
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, Page.new(history, locale: locale, libraries: libraries).render)
      end
    end
  end
end
