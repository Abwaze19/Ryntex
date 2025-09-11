require "test_helper"

class PrioritizeTasksJobTest < ActiveJob::TestCase
  test "enqueues and performs without error" do
    user = User.create!(email: "jobtest@example.com", password: "password123")
    board = user.boards.create!(title: "Job Test")
    list = board.lists.create!(title: "List 1", position: 1)
    c1 = list.cards.create!(title: "A", description: "a", position: 1)
    c2 = list.cards.create!(title: "B", description: "b", position: 2)

    # Test that the job can be enqueued and performed
    assert_enqueued_jobs 1 do
      PrioritizeTasksJob.perform_later(board.id, user.id)
    end
    
    # Perform the job - it should not raise an error
    assert_nothing_raised do
      perform_enqueued_jobs
    end
  end
end


