class WholeNumberValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.nil?

    unless value.finite? && value.frac.zero?
      record.errors.add(attribute, "must be a whole number")
    end
  end
end
