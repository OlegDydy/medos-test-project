class Api::V1::TagsController < Api::AuthenticatedController
  def index
    @tags = Tag.order(:name).all
    render :index
  end
end
