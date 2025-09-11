class ClientUpdateService
  def self.generate_progress_update(board)
    return sample_update if Rails.env.development?

    # Get board statistics
    total_cards = board.lists.joins(:cards).count
    completed_cards = board.lists.where("LOWER(title) IN (?)", ['done', 'completed', 'finished']).joins(:cards).count
    in_progress_cards = board.lists.where("LOWER(title) IN (?)", ['in progress', 'doing', 'working']).joins(:cards).count
    
    completion_percentage = total_cards > 0 ? (completed_cards.to_f / total_cards * 100).round : 0
    
    # Get recent activity (last 3 days)
    recent_cards = Card.joins(list: :board)
                      .where(boards: { id: board.id })
                      .where('cards.updated_at >= ?', 3.days.ago)
                      .order('cards.updated_at DESC')
                      .limit(5)

    # Calculate time metrics
    total_time_spent = Card.joins(list: :board)
                          .where(boards: { id: board.id })
                          .sum('cards.time_spent') || 0
    
    estimated_remaining = Card.joins(list: :board)
                             .where(boards: { id: board.id })
                             .where.not(lists: { title: ['Done', 'Completed', 'Finished'] })
                             .sum('cards.estimated_hours') || 0

    service = AiAgentService.new
    prompt = build_update_prompt(board, completion_percentage, recent_cards, total_time_spent, estimated_remaining)
    
    begin
      service.send(:chat, prompt)
    rescue StandardError
      sample_update
    end
  end

  private

  def self.build_update_prompt(board, completion_percentage, recent_cards, time_spent, estimated_remaining)
    recent_activity = recent_cards.map { |card| "- #{card.title}" }.join("\n")
    
    "Generate a professional, friendly project update for a client. Keep it concise and positive.

Project: #{board.title}
Progress: #{completion_percentage}% complete
Time spent: #{time_spent} hours
Estimated remaining: #{estimated_remaining} hours

Recent work completed:
#{recent_activity.presence || '- Setting up project foundation'}

Write a brief, professional update (2-3 paragraphs) that:
1. Highlights progress and recent accomplishments
2. Mentions what's coming next
3. Maintains a positive, confident tone
4. Is ready to copy-paste into an email

Don't include technical jargon. Focus on business value and outcomes."
  end

  def self.sample_update
    "Hi there! 👋

Great progress on the project this week! We're making solid headway with the core development work and have completed several key milestones. The foundation is looking strong and we're on track with our timeline.

Coming up next, I'll be focusing on the main features and testing to ensure everything works smoothly. I'll keep you posted on our progress and reach out if I need any feedback or clarification.

Thanks for your patience, and feel free to reach out with any questions!

Best regards"
  end
end
