json.status 200
json.data @tasks, partial: "models/task/short", as: :task
json.partial! "common/paginator"
