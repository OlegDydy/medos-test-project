class Task < ApplicationRecord
  belongs_to :user

  enum :status, { new: 0, in_progress: 1, complete: 2 }, default: :new, prefix: true

  paginates_per 24

  def self.ransackable_attributes(_auth_object = nil)
    %w[status date]
  end

  ransacker(:status, formatter: ->(v) { statuses[v] || v }) { |parent| parent.table[:status] }
end
