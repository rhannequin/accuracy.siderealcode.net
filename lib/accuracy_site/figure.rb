# frozen_string_literal: true

module AccuracySite
  module Figure
    SIGNIFICANT_DIGITS = 2
    SMALLEST_DECIMAL = 0.001
    SUPERSCRIPTS = "⁰¹²³⁴⁵⁶⁷⁸⁹".chars.freeze

    def self.format(value, decimal_separator: ".", thousands_separator: ",")
      return "0" if value.zero?

      rounded = Float(Kernel.format("%.#{SIGNIFICANT_DIGITS}g", value))
      exponent = Math.log10(rounded.abs).floor

      if rounded.abs < SMALLEST_DECIMAL
        mantissa = Kernel.format("%.#{SIGNIFICANT_DIGITS - 1}f", rounded / 10.0**exponent)
        scientific(mantissa, exponent, decimal_separator)
      else
        decimals = [SIGNIFICANT_DIGITS - 1 - exponent, 0].max
        decimal(Kernel.format("%.#{decimals}f", value.round(decimals)), decimal_separator, thousands_separator)
      end
    end

    def self.exact(value, decimal_separator: ".", thousands_separator: ",")
      return "0" if value.zero?

      mantissa, exponent = value.to_s.split("e")
      return decimal(mantissa, decimal_separator, thousands_separator) unless exponent

      scientific(mantissa.delete_suffix(".0"), Integer(exponent, 10), decimal_separator)
    end

    def self.count(value, thousands_separator: ",")
      group(value.to_s, thousands_separator)
    end

    def self.decimal(digits, decimal_separator, thousands_separator)
      integer, fraction = digits.split(".")
      [group(integer, thousands_separator), fraction].compact.join(decimal_separator)
    end

    def self.scientific(mantissa, exponent, decimal_separator)
      "#{mantissa.tr(".", decimal_separator)}×10#{superscript(exponent)}"
    end

    def self.group(integer, separator)
      sign = integer.start_with?("-") ? "-" : ""
      sign + integer.delete_prefix("-").reverse.scan(/\d{1,3}/).join(separator).reverse
    end

    def self.superscript(exponent)
      sign = exponent.negative? ? "⁻" : ""
      sign + exponent.abs.digits.reverse.map { SUPERSCRIPTS.fetch(it) }.join
    end
    private_class_method :decimal, :scientific, :group, :superscript
  end
end
