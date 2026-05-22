class Tag < ApplicationRecord
  has_and_belongs_to_many :tasks

  before_commit :can_be_changed

  private

  def can_be_changed
    return if !system

    errors.add(:system, :set, message: "System tags can not be deleted or changed")
    throw :abort
  end
end
