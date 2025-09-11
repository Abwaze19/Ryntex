email = "demo@example.com"
password = "password123"

user = User.find_or_create_by!(email: email) do |u|
  u.password = password
  u.password_confirmation = password
end

board = user.boards.find_or_create_by!(title: "Demo Board")

todo = board.lists.find_or_create_by!(title: "To Do", position: 1)
doing = board.lists.find_or_create_by!(title: "Doing", position: 2)

todo.cards.find_or_create_by!(title: "Add another list", description: "Try adding, editing and moving", position: 1)
todo.cards.find_or_create_by!(title: "Invite AI later", description: "Plan AI assist features next phase", position: 2, due_date: Date.today + 7)
doing.cards.find_or_create_by!(title: "Build Trello-like UI", description: "Drag and drop lists and cards", position: 1)

puts "Seeded demo user: #{email} / #{password}"
