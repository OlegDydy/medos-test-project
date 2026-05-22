@message = t(".success")
json.partial! "common/response" do
  json.partial! "models/admin/default.jbuilder", user: @user
end
json.jwt @token
