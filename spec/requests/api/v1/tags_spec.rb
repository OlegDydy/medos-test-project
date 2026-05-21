require 'rails_helper'

RSpec.describe "Api::V1::Tags", type: :request do
  path "/api/v1/tags" do
    get("list all tags") do
      security [ bearer_auth: [] ]

      response 200, "successful" do
        example 'application/json', :example, {
          "status": 200,
          "data": [ "tag-1", "tag-2" ]
        }

        run_test!
      end
    end
  end
end
