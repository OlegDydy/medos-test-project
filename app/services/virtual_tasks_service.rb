class VirtualTasksService
  def initialize(user)
    @user = user
  end

  def tasks_for_period(from, to)
    master_tasks = @user.master_tasks
    master_tasks = master_tasks.where(close_at: nil)
      .or(master_tasks.where("start_at >= ?", from).where("close_at <= ?", to))

    result = master_tasks.flat_map { |master| expected_tasks(master, from, to) }
    result += detached_tasks(result, from, to)
    result.sort_by(&:date)
  end

  private

  def detached_tasks(tasks, from, to)
    result = Task.where(date: from..to).where.not(id: tasks.map(&:id).select(&:present?))
    result.to_a
  end

  # TODO: В идеале нужно считать всё в часовом поясе пользователя
  def expected_tasks(master, from, to)
    result = master.tasks.where(date: from..to).to_a
    all_task_dates(master, from, to).each do |date|
      task = ensure_task(result, master, date, master.start_at)

      task.name ||= master.name
      task.description ||= master.description
    end

    result
  end

  def ensure_task(tasks, master, date, start_at)
    result = tasks.find { |task| task.date.month == date.month && task.date.day == date.day }
    unless result
      date_with_time = Time.new(date.year, date.month, date.day, start_at.hour, start_at.min, start_at.sec)
      result = Task.new(master_task: master, status: :new, user_id: master.user_id, date: date_with_time)
      tasks << result
    end
    result
  end

  def all_task_dates(master, from, to)
    master_range = master.start_at.to_date..master.close_at&.to_date

    period = (from.to_date..to.to_date)
    period = if master_range.end
      period.select { |date| master_range.include?(date) }
    else
      period.select { |date| date >= master_range.begin }
    end

    case master.repeat
    when "even"
      period.select { |date| date.day.even? }
    when "odd"
      period.select { |date| date.day.odd? }
    when "every_day"
      step = master.schedule.first.to_i
      start_day = master.start_at.to_date
      period.select { |date| ((date - start_day) % step).zero? }
    when "every_month"
      day_of_month = master.schedule.first.to_i
      period.select { |date| date.day == day_of_month }
    when "dates"
      dates = master.parsed_schedule
      period.select do |date|
        dates.any? { |item| date.month == item[:month] && date.day == item[:day] }
      end
    end
  end
end
