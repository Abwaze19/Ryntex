json.extract! card, :id, :title, :description, :position, :due_date, :list_id, :created_at, :updated_at
json.url card_url(card, format: :json)
