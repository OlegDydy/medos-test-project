class Admins::SessionsController < Devise::SessionsController
  respond_to :json

  def create
    super()
  end

  private

  def respond_with(resource, _opt = {})
    token = request.env["warden-jwt_auth.token"]
    headers["Authorization"] = token
    @user = resource

    render :create, status: :ok
  end

  def respond_to_on_destroy(non_navigational_status: :no_content)
    if request.headers["Authorization"].present?
      jwt = JWT.decode(request.headers["Authorization"].split.last, Rails.configuration.jwt_secret).first
      current_user = Admin.find(jwt["sub"])
    end

    if current_user
      render json: { status: 200, message: "Logged out successfully" }, status: :ok
    else
      render json: { status: 401, message: "No active session" }, status: :unathorized
    end
  end
end
