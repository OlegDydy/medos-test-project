json.id task.id || "#{task.master_task_id}-#{task.date.month}-#{task.date.day}"
json.status task.status
json.title task.name
json.description task.description
json.date task.date
json.tags task.tag_strings
json.master_task_id task.master_task_id
