class Tag < ApplicationRecord
  has_and_belongs_to_many :tasks

  before_destroy :can_be_deleted

  private

  def can_be_deleted
    return if !system

    errors.add(:system, :set, message: "System tags can not be deleted")
    throw :abort
  end
end
