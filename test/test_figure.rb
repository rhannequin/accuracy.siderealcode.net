# frozen_string_literal: true

require_relative "test_helper"

class TestFigure < Minitest::Test
  def test_keeps_two_significant_digits
    assert_equal "0.77", AccuracySite::Figure.format(0.7712)
    assert_equal "9.6", AccuracySite::Figure.format(9.6349)
    assert_equal "23", AccuracySite::Figure.format(23.41)
  end

  def test_keeps_every_digit_of_large_values
    assert_equal "1,893", AccuracySite::Figure.format(1893.2)
  end

  def test_writes_small_values_in_scientific_notation
    assert_equal "5.0×10⁻⁴", AccuracySite::Figure.format(0.000499575)
    assert_equal "2.5×10⁻⁸", AccuracySite::Figure.format(0.0000000252612)
  end

  def test_rounds_across_a_power_of_ten
    assert_equal "10", AccuracySite::Figure.format(9.96)
    assert_equal "0.0010", AccuracySite::Figure.format(0.000996)
  end

  def test_writes_zero
    assert_equal "0", AccuracySite::Figure.format(0.0)
  end

  def test_keeps_the_sign_of_negative_values
    assert_equal "-0.062", AccuracySite::Figure.format(-0.0624)
    assert_equal "-4.0×10⁻⁴", AccuracySite::Figure.format(-0.0004)
  end

  def test_groups_thousands_in_counts
    assert_equal "1,893", AccuracySite::Figure.count(1893)
    assert_equal "800", AccuracySite::Figure.count(800)
  end

  def test_writes_exact_values_as_given
    assert_equal "0.01", AccuracySite::Figure.exact(0.01)
    assert_equal "0", AccuracySite::Figure.exact(0.0)
    assert_equal "5×10⁻⁵", AccuracySite::Figure.exact(0.00005)
    assert_equal "5.1×10⁻⁵", AccuracySite::Figure.exact(0.000051)
  end
end
