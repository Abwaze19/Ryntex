class SmartNotificationsService
  def self.generate_for_board(board)
    notifications = []
    
    # Check for stale tasks
    stale_cards = Card.joins(list: :board)
                     .where(boards: { id: board.id })
                     .where('cards.updated_at < ?', 5.days.ago)
                     .where.not(lists: { title: ['Done', 'Completed', 'Finished'] })
                     .limit(3)
    
    if stale_cards.any?
      notifications << {
        type: 'gentle_nudge',
        icon: '⏰',
        title: 'Gentle Reminder',
        message: "#{stale_cards.count} tasks haven't been updated in 5+ days",
        action: 'Review stale tasks',
        priority: 'medium'
      }
    end
    
    # Check for overdue tasks
    overdue_cards = Card.joins(list: :board)
                       .where(boards: { id: board.id })
                       .where('due_date < ?', Date.current)
                       .where.not(lists: { title: ['Done', 'Completed', 'Finished'] })
                       .count
    
    if overdue_cards > 0
      notifications << {
        type: 'urgent_nudge',
        icon: '🚨',
        title: 'Attention Needed',
        message: "#{overdue_cards} #{'task'.pluralize(overdue_cards)} past due date",
        action: 'Review overdue tasks',
        priority: 'high'
      }
    end
    
    # Check for client communication gaps
    days_since_update = (Date.current - board.updated_at.to_date).to_i
    if days_since_update >= 3
      notifications << {
        type: 'client_nudge',
        icon: '💬',
        title: 'Client Communication',
        message: "No updates sent in #{days_since_update} days",
        action: 'Send client update',
        priority: 'medium'
      }
    end
    
    # Check for completion milestones
    completion_percentage = calculate_completion_percentage(board)
    milestone_reached = check_milestone(board, completion_percentage)
    
    if milestone_reached
      notifications << {
        type: 'celebration',
        icon: '🎉',
        title: 'Milestone Reached!',
        message: "#{completion_percentage}% complete - great progress!",
        action: 'Share with client',
        priority: 'positive'
      }
    end
    
    # Check for budget alerts
    budget_status = check_budget_status(board)
    if budget_status[:alert]
      notifications << {
        type: 'budget_alert',
        icon: '💰',
        title: 'Budget Alert',
        message: budget_status[:message],
        action: 'Review time estimates',
        priority: budget_status[:priority]
      }
    end
    
    notifications.sort_by { |n| priority_order(n[:priority]) }
  end
  
  private
  
  def self.calculate_completion_percentage(board)
    total_cards = board.lists.joins(:cards).count
    completed_cards = board.lists.where("LOWER(lists.title) IN (?)", ['done', 'completed', 'finished']).joins(:cards).count
    
    return 0 if total_cards == 0
    (completed_cards.to_f / total_cards * 100).round
  end
  
  def self.check_milestone(board, completion_percentage)
    # Check if we've recently hit a milestone (25%, 50%, 75%, 90%)
    milestones = [25, 50, 75, 90]
    recent_activity = board.updated_at > 1.day.ago
    
    milestones.include?(completion_percentage) && recent_activity
  end
  
  def self.check_budget_status(board)
    total_estimated = Card.joins(list: :board)
                         .where(boards: { id: board.id })
                         .sum(:estimated_hours) || 0
    
    total_spent = Card.joins(list: :board)
                     .where(boards: { id: board.id })
                     .sum(:time_spent) || 0
    
    return { alert: false } if total_estimated == 0
    
    if total_spent > total_estimated * 1.2
      {
        alert: true,
        message: "#{((total_spent / total_estimated - 1) * 100).round}% over time estimate",
        priority: 'high'
      }
    elsif total_spent > total_estimated * 0.9
      {
        alert: true,
        message: "Approaching time estimate limit",
        priority: 'medium'
      }
    else
      { alert: false }
    end
  end
  
  def self.priority_order(priority)
    case priority
    when 'high' then 1
    when 'medium' then 2
    when 'positive' then 3
    else 4
    end
  end
end
