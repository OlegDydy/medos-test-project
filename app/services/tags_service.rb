class TagsService
  def initialize(tags)
    @tags = tags
  end

  def assign(tag_strings, next_tags)
    new_tag_names = next_tags - tag_strings
    gone_tags = @tags.select { |tag| !next_tags.include?(tag.name) }

    new_tags = Tag.where(name: new_tag_names).to_a
    new_tag_names.each do |tag_name|
      next if new_tags.any? { |tag| tag.name == tag_name }

      new_tags << Tag.create!(name: tag_name)
    end

    @tags.delete(gone_tags)
    @tags << new_tags
  end
end
