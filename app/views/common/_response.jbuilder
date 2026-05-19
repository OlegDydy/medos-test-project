json.code @status || 200
json.message @message || t(".success")
json.data do
  yield
end
