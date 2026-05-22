@message = t(".success")
json.partial! "common/response"
json.data @user, partial: "models/user/default", as: :user
json.jwt @token
