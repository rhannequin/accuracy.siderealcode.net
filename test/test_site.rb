# frozen_string_literal: true

require "tmpdir"
require_relative "test_helper"

class TestSite < Minitest::Test
  def test_writes_a_page_per_language_and_the_assets
    report = AccuracySite::Report.load(FIXTURE_REPORT)

    Dir.mktmpdir do |directory|
      AccuracySite::Site.build([report], directory)

      english = File.read(File.join(directory, "index.html"))
      french = File.read(File.join(directory, "fr", "index.html"))
      assert_includes english, %(<html lang="en">)
      assert_includes french, %(<html lang="fr">)
      assert_includes french, %(href="../styles.css")
      assert File.exist?(File.join(directory, "styles.css"))
    end
  end

  def test_writes_a_page_per_library_with_links_between_them
    reports = [FIXTURE_REPORT, *FIXTURE_LIBRARY_REPORTS.values].map { AccuracySite::Report.load(it) }

    Dir.mktmpdir do |directory|
      AccuracySite::Site.build(reports, directory)

      ephem = File.read(File.join(directory, "fr", "ephem", "index.html"))
      astronoby = File.read(File.join(directory, "index.html"))
      assert File.exist?(File.join(directory, "iers", "index.html"))
      assert File.exist?(File.join(directory, "horologium", "index.html"))
      assert_includes ephem, %(href="../../styles.css")
      assert_includes ephem, %(<a href="../../ephem/" hreflang="en")
      assert_includes ephem, %(<a href="../../fr/ephem/" aria-current="page">Ephem</a>)
      assert_includes ephem, %(<a href="../../fr/">Astronoby</a>)
      assert_includes astronoby, %(<a href="./" aria-current="page">Astronoby</a>)
      assert_includes astronoby, %(<a href="horologium/">Horologium</a>)
    end
  end

  def test_rejects_a_report_of_an_unknown_library
    data = JSON.parse(File.read(FIXTURE_REPORT))
    data["subject"]["name"] = "caelus"

    Dir.mktmpdir do |directory|
      assert_raises(AccuracySite::Library::Unknown) do
        AccuracySite::Site.build([AccuracySite::Report.new(data)], directory)
      end
    end
  end
end
