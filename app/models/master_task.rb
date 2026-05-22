# TODO: возможные улучшения:
# - Неизменяемость - Если происходит изменение свойств повтора старая мастер задача завершается, а вместо неё создается
#   новая с другими настройками. Это позволит избежать появления в прошлом незакрытых задач
# - Или упростить логику и создавать задачи через Sidekiq
class MasterTask < ApplicationRecord
  belongs_to :user
  has_many :tasks
  has_and_belongs_to_many :tags

  enum :repeat, { even: 0, odd: 1, every_day: 2, every_month: 3, dates: 4 }, default: :new, prefix: true

  validate :check_schedule, if: :repeat_changed?

  before_validation :update_schedule

  def self.ransackable_associations(_auth_object = nil)
    %w[tags]
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[status date]
  end

  def tag_strings
    tags.map(&:name)
  end

  def tags=(next_tags)
    return super if next_tags.blank? || !next_tags[0].is_a?(String)

    transaction { TagsService.new(tags).assign(tag_strings, next_tags) }
  end

  def parsed_schedule
    case repeat
    when "even", "odd"
      []
    when "every_day", "every_month"
      [ schedule.first.to_i ]
    when "dates"
      schedule.map do |item|
        month, day = item.split("-").map(&:to_i)
        { month: month, day: day }
      end
    end
  end

  def schedule=(value)
    @custom_schedule = value
    update_schedule
  end

  private

  def update_schedule
    errors.delete(:schedule)

    value = @custom_schedule
    case repeat
    when "even", "odd"
      value = []
    when "every_day"
      return errors.add(:schedule, :required) if value.blank?

      value = [ value.first.to_s ]
    when "every_month"
      return errors.add(:schedule, :required) if value.blank?
      return errors.add(:schedule, :in, count: 1..31) unless (1..31).include?(value.first.to_i)

      value = [ value.first.to_s ]
    when "dates"
      return errors.add(:schedule, :required) if value.blank?

      value = value.map(&:with_indifferent_access)
      return errors.add(:schedule, :invalid_format) unless value.all? do |item|
        item.key?(:day) && item.key?(:month) && (1..31).include?(item[:day].to_i) && (1..12).include?(item[:month].to_i)
      end

      value = value.map { |item| "#{item[:month]}-#{item[:day]}" }
    end

    self[:schedule] = value
  end

  def check_schedule
    errors.add(:schedule, :must_change_together) if ![ "even", "odd" ].include?(repeat) && schedule.blank?
  end
end
