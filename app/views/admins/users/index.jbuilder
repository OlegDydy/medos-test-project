json.status 200
json.data @users, partial: "models/user/admin", as: :user
json.partial! "common/paginator"
