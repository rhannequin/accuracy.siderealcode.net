# frozen_string_literal: true

module AccuracySite
  module Site
    PUBLIC = File.join(ROOT, "public")

    def self.build(reports, directory)
      history = History.new(reports)

      FileUtils.rm_rf(directory)
      FileUtils.mkdir_p(directory)
      FileUtils.cp_r(Dir[File.join(PUBLIC, "*")], directory)

      Locale.all.each do |locale|
        path = File.join(directory, locale.path, "index.html")
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, Page.new(history, locale: locale).render)
      end
    end
  end
end
