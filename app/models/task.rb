class Task < ApplicationRecord
  belongs_to :user
  has_and_belongs_to_many :tags

  enum :status, { new: 0, in_progress: 1, complete: 2 }, default: :new, prefix: true

  paginates_per 24

  def self.ransackable_associations(_auth_object = nil)
    %w[tags]
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[status date]
  end

  ransacker(:status, formatter: ->(v) { statuses[v] || v }) { |parent| parent.table[:status] }

  def tag_strings
    tags.map(&:name)
  end

  def tags=(next_tags)
    return super if next_tags.blank? || !next_tags[0].is_a?(String)

    transaction do
      new_tag_names = next_tags - tag_strings
      gone_tags = tags.select { |tag| !next_tags.include?(tag.name) }

      new_tags = Tag.where(name: new_tag_names).to_a
      new_tag_names.each do |tag_name|
        next if new_tags.any? { |tag| tag.name == tag_name }

        new_tags << Tag.create!(name: tag_name)
      end

      tags.delete(gone_tags)
      tags << new_tags
    end
  end
end
