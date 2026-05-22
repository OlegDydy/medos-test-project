json.id task.id || "#{task.master_id}:#{task.date.month}:#{task.date.day}"
json.status task.status
json.title task.name
json.date task.date
json.master_task_id = task.master_task_id
