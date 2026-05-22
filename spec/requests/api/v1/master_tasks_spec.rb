require 'rails_helper'

RSpec.describe "Api::V1::MasterTasks", type: :request do
  basic_example = {
    "status" => 200,
    "data" => {
      "id" => 1,
      "title" => "New repeat task",
      "description" => nil,
      "start_at" => "2026-06-09T12:51:00.000Z",
      "repeat" => "dates",
      "schedule" => [
        { day: 9, month: 6 }
      ],
      "tags" => [ "scheduled", "special" ]
    }
  }

  path "/api/v1/master_tasks" do
    get("list master tasks") do
      security [ bearer_auth: [] ]

      response 200, "successful" do
        example 'application/json', :example, { "status": 200, "data": [ basic_example ] }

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
          start_at: { type: :string, format: "date-time" },
          repeat: { type: :string, enum: %w[even odd every_day every_month dates] },
          schedule: {
            anyOf: [
              {
                description: "For `dates` variant",
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    day: { type: :integer, minimum: 1, maximum: 31 },
                    month: { type: :integer, minimum: 1, maximum: 12 }
                  },
                  required: %w[day month]
                }
              },
              { type: :array, items: { type: :number } }
            ]
          },
          tags: { type: :array, items: { type: :string } }
        },
        required: %w[name start_at]
      }
      request_body_example name: 'New task', value: {
        name: 'New repeated Task',
        description: '',
        start_at: '2026-06-09T12:51:00Z',
        repeat: 'dates',
        schedule: [ { day: 9, month: 6 } ],
        tags: [ "scheduled", "special" ]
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

  path "/api/v1/master_tasks/{id}" do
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
          start_at: { type: :string, format: "date-time" },
          close_at: { type: :string, format: "date-time" },
          repeat: { type: :string, enum: %w[even odd every_day every_month dates] },
          schedule: {
            anyOf: [
              {
                description: "For `dates` variant",
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    day: { type: :integer, minimum: 1, maximum: 31 },
                    month: { type: :integer, minimum: 1, maximum: 12 }
                  },
                  required: %w[day month]
                }
              },
              { type: :array, items: { type: :number } }
            ]
          },
          tags: { type: :array, items: { type: :string } }
        }
      }
      request_body_example name: 'New task', value: {
        name: 'New repeated Task',
        description: '',
        start_at: '2026-06-09T12:51:00Z',
        repeat: 'dates',
        schedule: [ { day: 9, month: 6 } ],
        tags: [ "scheduled", "special" ]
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
  end
end
