json.pagination do
  json.page @paginator.current_page
  json.totalPages @paginator.total_pages
  json.perPage @paginator.limit_value
end
