require "swagger_helper"

RSpec.describe "tasks", type: :request do
  basic_example = {
    "status" => 200,
    "data" => {
      "id" => 1,
      "status" => "new",
      "name" => "New task",
      "description" => nil,
      "date" => "2026-01-01T12:51:00.000+0300",
      "master_task_id" => nil,
      "tags" => [ "scheduled", "call" ]
    }
  }

  path "/api/v1/tasks" do
    get("list tasks") do
      parameter name: "page", in: :query, type: :integer, default: 1
      parameter name: "q[status_in][]", in: :query,
                schema: { type: :array, items: { type: :string, enum: %w[new in_progress complete] } }
      parameter name: "q[date_gteq]", in: :query, schema: { type: :string, format: "date-time" }
      parameter name: "q[date_lteq]", in: :query, schema: { type: :string, format: "date-time" }
      security [ bearer_auth: [] ]

      response 200, "successful" do
        example 'application/json', :example, {
          status: 200,
          data: [
            {
              id: 1,
              name: "Test Task",
              status: "new",
              date: "2026-01-01T12:51:00.000+0300"
            }
          ],
          pagination: { page: 1, totalPages: 1, perPage: 24 }
        }

        run_test!
      end

      response 401, "Unauthorized" do
        run_test!
      end
    end

    post("create task") do
      consumes 'application/json'
      parameter name: "task", in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          description: { type: :string },
          date: { type: :string, format: "date-time" },
          status: { type: :string, enum: %w[new in_progress complete cancelled] },
          master_task_id: { type: :integer },
          tags: { type: :array, items: { type: :string } }
        },
        required: %w[name date]
      }
      request_body_example name: 'New task', value: {
        name: 'New Task',
        description: '',
        date: '2026-01-01T12:51:00Z',
        status: 'new',
        master_task_id: nil,
        tags: [ "scheduled", "call" ]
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

  path "/api/v1/tasks/{id}" do
    parameter name: "id", in: :path, type: :integer, description: "Task id"

    get("show task") do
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

    patch("update task") do
      consumes 'application/json'
      parameter name: "task", in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          description: { type: :string },
          date: { type: :string, format: "date-time" },
          status: { type: :string, enum: %w[new in_progress complete cancelled] },
          master_task_id: { type: :integer },
          tags: { type: :array, items: { type: :string } }
        },
        required: %w[name date]
      }
      security [ bearer_auth: [] ]

      response(200, "successful") do
        let(:id) { 1 }
        let(:request_params) do
          {
            name: "New task",
            description: "description",
            date: "2026-01-01T12:50:00",
            status: "new",
            master_task_id: nil,
            tags: [ "scheduled", "call" ]
          }
        end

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

    delete("delete task") do
      security [ bearer_auth: [] ]

      response 200, "successful" do
        let(:id) { 1 }

        example 'application/json', :example, { status: 200, message: "Task successfully deleted" }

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

  path "/api/v1/tasks/calendar" do
    get("calendar") do
      parameter name: "from", in: :query, schema: { type: :string, format: "date-time" }, required: true
      parameter name: "to", in: :query, schema: { type: :string, format: "date-time" }, required: true
      security [ bearer_auth: [] ]

      response 200, "successful" do
        example 'application/json', :example, {
          "status": 200,
          "data": [ basic_example ]
        }

        run_test!
      end

      response 401, "Unauthorized" do
        run_test!
      end
    end
  end
end
