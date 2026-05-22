require "swagger_helper"

RSpec.describe "admin users", type: :request do
  basic_example = {
    id: 1,
    email: "user-1@example.com",
    password: "password"
  }

  path "/admin/users" do
    get("list users") do
      tags "Admin"

      parameter name: "page", in: :query, type: :integer, default: 1
      parameter name: "q[email_in][]", in: :query, schema: { type: :array, items: { type: :string } }
      parameter name: "q[email_matches]", in: :query, schema: { type: :string }
      security [ bearer_auth: [] ]

      response 200, "successful" do
        example 'application/json', :example, {
          status: 200,
          data: [ basic_example ],
          pagination: { page: 1, totalPages: 1, perPage: 24 }
        }

        run_test!
      end

      response 401, "Unauthorized" do
        run_test!
      end
    end

    post("create user") do
      tags "Admin"

      consumes 'application/json'
      parameter name: "user", in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string },
          name: { type: :string }
        },
        required: %w[email password name]
      }
      request_body_example name: 'New user', value: {
        email: "user@example.com",
        password: "password",
        name: 'New User'
      }
      security [ bearer_auth: [] ]

      response 200, "successful" do
        example 'application/json', :example, basic_example

        run_test!
      end

      response 401, "Unauthorized" do
        run_test!
      end
    end
  end

  path "/admin/users/{id}" do
    parameter name: "id", in: :path, type: :integer, description: "User id"

    get("show user") do
      tags "Admin"
      security [ bearer_auth: [] ]

      response 200, "successful" do
        let(:id) { 1 }

        example 'application/json', :example, basic_example

        run_test!
      end

      response 404, "not found" do
        let(:id) { 123 }

        run_test!
      end

      response 401, "unauthorized" do
        run_test!
      end
    end

    patch("update user") do
      tags "Admin"

      consumes 'application/json'
      parameter name: "user", in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string },
          name: { type: :string }
        }
      }
      security [ bearer_auth: [] ]

      response(200, "successful") do
        let(:id) { 1 }
        let(:request_params) { basic_example }

        example 'application/json', :example, basic_example

        run_test!
      end

      response 400, "bad request" do
        let(:id) { 1 }

        run_test!
      end

      response 404, "not found" do
        let(:id) { 123 }

        run_test!
      end

      response 401, "unauthorized" do
        run_test!
      end
    end

    delete("delete user") do
      tags "Admin"

      security [ bearer_auth: [] ]

      response 200, "successful" do
        let(:id) { 1 }

        example 'application/json', :example, { status: 200, message: "User destroyed" }

        run_test!
      end

      response 400, "not found" do
        let(:id) { 123 }

        run_test!
      end

      response 401, 'unauthorized' do
        run_test!
      end
    end
  end
end
