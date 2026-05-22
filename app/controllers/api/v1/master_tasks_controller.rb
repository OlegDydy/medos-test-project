class Api::V1::MasterTasksController < Api::AuthenticatedController
  before_action :find_task, only: %i[show update]

  def index
    @tasks = current_user.master_tasks
    render :index
  end

  def create
    @task = current_user.master_tasks.create!(create_params)
    render :show
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :bad_request
  end

  def show
    render :show
  end

  def update
    @task.update!(update_params)

    render :show
  end

  private

  def find_task
    @task = current_user.master_tasks.find(params[:id])
  rescue ActiveRecord::RecordNotFound => e
    @message = "Not found"
    @status = 404
    render "error/error", status: :not_found
  end

  def create_params
    result = params.permit(:name, :description, :start_at, :repeat, tags: [])
    result.merge(permit_schedule(result[:repeat]))
  end

  def update_params
    result = params.permit(:name, :description, :start_at, :close_at, :repeat, tags: [])
    result.merge(permit_schedule(result[:repeat] || @task.repeat))
  end

  def permit_schedule(repeat)
    if repeat == "dates"
      params.permit(schedule: [ :day, :month ])
    else
      params.permit(schedule: [])
    end
  end
end
