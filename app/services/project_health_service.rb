class ProjectHealthService
  def self.analyze(board)
    return sample_health_check if Rails.env.development?
    
    # Calculate health metrics
    health_data = {
      timeline_risk: calculate_timeline_risk(board),
      budget_status: calculate_budget_status(board),
      client_satisfaction: predict_client_satisfaction(board),
      overall_score: 0
    }
    
    # Calculate overall health score (0-100)
    health_data[:overall_score] = (
      health_data[:timeline_risk][:score] * 0.4 +
      health_data[:budget_status][:score] * 0.3 +
      health_data[:client_satisfaction][:score] * 0.3
    ).round
    
    health_data
  end
  
  private
  
  def self.calculate_timeline_risk(board)
    total_cards = board.lists.joins(:cards).count
    completed_cards = board.lists.where("LOWER(title) IN (?)", ['done', 'completed', 'finished']).joins(:cards).count
    overdue_cards = Card.joins(list: :board)
                       .where(boards: { id: board.id })
                       .where('due_date < ?', Date.current)
                       .where.not(lists: { title: ['Done', 'Completed', 'Finished'] })
                       .count
    
    completion_rate = total_cards > 0 ? (completed_cards.to_f / total_cards * 100).round : 0
    
    if overdue_cards > 0
      { score: 30, status: "high_risk", message: "#{overdue_cards} overdue tasks need attention" }
    elsif completion_rate < 25
      { score: 60, status: "medium_risk", message: "Project just getting started" }
    elsif completion_rate > 75
      { score: 95, status: "on_track", message: "Excellent progress, almost done!" }
    else
      { score: 80, status: "on_track", message: "Steady progress, looking good" }
    end
  end
  
  def self.calculate_budget_status(board)
    total_estimated = Card.joins(list: :board)
                         .where(boards: { id: board.id })
                         .sum(:estimated_hours) || 0
    
    total_spent = Card.joins(list: :board)
                     .where(boards: { id: board.id })
                     .sum(:time_spent) || 0
    
    if total_estimated == 0
      { score: 70, status: "unknown", message: "Add time estimates for better tracking" }
    elsif total_spent > total_estimated * 1.2
      { score: 40, status: "over_budget", message: "#{((total_spent / total_estimated - 1) * 100).round}% over estimated time" }
    elsif total_spent > total_estimated * 0.9
      { score: 70, status: "near_budget", message: "Close to time estimate, monitor closely" }
    else
      { score: 90, status: "under_budget", message: "Well within time estimates" }
    end
  end
  
  def self.predict_client_satisfaction(board)
    # Simple heuristic based on communication patterns
    days_since_update = (Date.current - board.updated_at.to_date).to_i
    
    if days_since_update > 7
      { score: 40, status: "needs_attention", message: "Client hasn't heard from you in #{days_since_update} days" }
    elsif days_since_update > 3
      { score: 70, status: "should_update", message: "Consider sending a progress update" }
    else
      { score: 90, status: "good", message: "Recent activity, client likely satisfied" }
    end
  end
  
  def self.sample_health_check
    {
      timeline_risk: { score: 85, status: "on_track", message: "Steady progress, looking good" },
      budget_status: { score: 90, status: "under_budget", message: "Well within time estimates" },
      client_satisfaction: { score: 80, status: "good", message: "Recent activity, client likely satisfied" },
      overall_score: 85
    }
  end
end
