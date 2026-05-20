class Api::AuthenticatedController < ApplicationController
  before_action :authenticate_user!

  # def current_user
  #   User.new
  # end
end
