class Admins::UsersController < ApplicationController
  before_action :authenticate_admin!
  before_action :find_user, only: %i[show update destroy]

  def index
    @q = User.ransack(params[:q])
    @users = @q.result.page(params[:page])
    @paginator = @users

    render :index
  end

  def show
    render :show
  end

  def create
    @user = User.create!(create_params)
    render :show
  rescue ActionController::ParameterMissing => e
    @message = e.message
    render "error/error", status: :bad_request
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :bad_request
  end

  def update
    @user.update!(update_params)
    render :show
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :bad_request
  end

  def destroy
    @user.destroy!
    render :destroy
  rescue ActiveRecord::RecordInvalid => e
    @message = e.record.errors.map(&:full_message).join("\n")
    render "error/error", status: :bad_request
  end

  private

  def find_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    @message = "Not found"
    @status = 404
    render "error/error", status: :not_found
  end

  def create_params
    params.permit(:email, :password, :name)
  end

  def update_params
    params.permit(:email, :password, :name)
  end
end
