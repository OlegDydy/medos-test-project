class Api::V1::TasksController < Api::AuthenticatedController
  before_action :find_task, only: %i[show update destroy]

  def index
    @q = current_user.tasks.ransack(params[:q])
    @tasks = @q.result.includes(:master_task).page(params[:page])
    @paginator = @tasks
    render :index
  end

  def show
    render :show
  end

  def create
    @task = current_user.tasks.create!(create_params)
    render :show
  rescue ActionController::ParameterMissing => e
    @message = e.message
    render "error/error", status: :bad_request
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :bad_request
  end

  def update
    @task.update!(update_params)

    render :show
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :not_found
  end

  def destroy
    @task.destroy!
    render :destroy
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :not_found
  end

  def calendar
    from, to = params.expect(:from, :to)
    from = Time.parse(from)
    to = Time.parse(to)

    @tasks = VirtualTasksService.new(current_user).tasks_for_period(from, to)

    render :calendar
  rescue ArgumentError => e
    @message = e.message
    render "error/error", status: :bad_request
  end

  private

  def find_task
    @task = current_user.tasks.find(params[:id])
  rescue ActiveRecord::RecordNotFound => e
    @message = "Not found"
    @status = 404
    render "error/error", status: :not_found
  end

  def create_params
    params.permit(:name, :description, :status, :date, :master_task_id, tags: [])
  end

  def update_params
    params.permit(:name, :description, :status, :date, tags: [])
  end
end
