class Task < ApplicationRecord
  belongs_to :user
  belongs_to :master_task
  has_and_belongs_to_many :tags

  # TODO: Возможно уже можно добавить AASM для переходами между состояниями
  enum :status, { new: 0, in_progress: 1, complete: 2, cancelled: 3 }, default: :new, prefix: true

  paginates_per 24

  # TODO: Следует переделать поиск по тегам с учетом тегов повторяемой задачи
  def self.ransackable_associations(_auth_object = nil)
    %w[tags]
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[status date]
  end

  ransacker(:status, formatter: ->(v) { statuses[v] || v }) { |parent| parent.table[:status] }

  def name
    super || master_task&.name
  end

  def description
    super || master_task&.description
  end

  def inherited_tags
    tags.exists? ? tags : master_task&.tags.to_a
  end

  def tag_strings
    inherited_tags.map(&:name)
  end

  def tags=(next_tags)
    return super if next_tags.blank? || !next_tags[0].is_a?(String)

    transaction { TagsService.new(tags).assign(tag_strings, next_tags) }
  end
end
