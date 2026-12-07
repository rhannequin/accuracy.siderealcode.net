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
end
