class SmartDueDateService
  def self.suggest_due_date(card, context = {})
    # For development, return smart suggestions based on task complexity
    return development_suggestion(card) if Rails.env.development?

    begin
      service = AiAgentService.new
      prompt = build_due_date_prompt(card, context)
      
      response = service.send(:chat, prompt)
      parse_due_date_response(response, card)
    rescue StandardError => e
      Rails.logger.warn "Smart due date suggestion failed: #{e.message}"
      fallback_suggestion(card)
    end
  end

  def self.suggest_project_timeline(board)
    cards = board.lists.joins(:cards).includes(:cards).flat_map(&:cards)
    return {} if cards.empty?

    # Calculate intelligent timeline based on task dependencies and complexity
    suggestions = {}
    current_date = Date.current
    
    # Group cards by priority and estimated hours
    high_priority = cards.select { |c| c.priority && c.priority >= 4 }
    medium_priority = cards.select { |c| c.priority && c.priority == 3 }
    low_priority = cards.select { |c| c.priority && c.priority <= 2 }
    
    # Suggest timeline for high priority tasks first
    offset_days = 0
    
    high_priority.each do |card|
      days_needed = calculate_days_needed(card)
      suggestions[card.id] = current_date + offset_days.days + days_needed.days
      offset_days += days_needed + 1 # Add buffer day
    end
    
    # Medium priority tasks
    medium_priority.each do |card|
      days_needed = calculate_days_needed(card)
      suggestions[card.id] = current_date + offset_days.days + days_needed.days
      offset_days += days_needed
    end
    
    # Low priority tasks
    low_priority.each do |card|
      days_needed = calculate_days_needed(card)
      suggestions[card.id] = current_date + offset_days.days + days_needed.days
      offset_days += days_needed
    end
    
    suggestions
  end

  def self.analyze_workload_balance(user, date_range = 7.days)
    # Analyze user's current workload and suggest optimal scheduling
    start_date = Date.current
    end_date = start_date + date_range
    
    # Get all cards with due dates in the range
    cards = Card.joins(list: :board)
                .where(boards: { user_id: user.id })
                .where(due_date: start_date..end_date)
                .includes(:list)
    
    daily_workload = {}
    
    cards.each do |card|
      date = card.due_date
      daily_workload[date] ||= { hours: 0, cards: [] }
      daily_workload[date][:hours] += card.estimated_hours || 2.0
      daily_workload[date][:cards] << card
    end
    
    # Identify overloaded days and suggest redistributions
    overloaded_days = daily_workload.select { |date, data| data[:hours] > 8 }
    underloaded_days = daily_workload.select { |date, data| data[:hours] < 4 }
    
    {
      daily_workload: daily_workload,
      overloaded_days: overloaded_days,
      underloaded_days: underloaded_days,
      recommendations: generate_balance_recommendations(overloaded_days, underloaded_days)
    }
  end

  private

  def self.development_suggestion(card)
    base_days = case card.priority
                when 5 then 1 # Critical - ASAP
                when 4 then 3 # Urgent - 3 days
                when 3 then 7 # High - 1 week
                when 2 then 14 # Medium - 2 weeks
                else 21 # Low - 3 weeks
                end
    
    # Adjust based on estimated hours
    if card.estimated_hours
      complexity_days = (card.estimated_hours / 4.0).ceil # 4 hours per day
      base_days = [base_days, complexity_days].max
    end
    
    # Add some realistic buffer
    buffer_days = case card.priority
                  when 5 then 0
                  when 4 then 1
                  else 2
                  end
    
    suggested_date = Date.current + (base_days + buffer_days).days
    
    {
      suggested_date: suggested_date,
      reasoning: generate_reasoning(card, base_days, buffer_days),
      confidence: calculate_confidence(card),
      alternative_dates: generate_alternatives(suggested_date, card)
    }
  end

  def self.build_due_date_prompt(card, context)
    "Suggest a realistic due date for this task:
    
    Task: #{card.title}
    Description: #{card.description}
    Priority: #{card.priority}/5 (5=Critical, 1=Low)
    Estimated Hours: #{card.estimated_hours || 'Not specified'}
    Current Date: #{Date.current}
    
    Context:
    - Board: #{card.list.board.title}
    - List: #{card.list.title}
    - Other tasks: #{context[:other_tasks_count] || 'Unknown'}
    
    Consider:
    1. Task complexity and estimated time
    2. Priority level urgency
    3. Realistic work schedules (not weekends for business tasks)
    4. Buffer time for revisions/feedback
    
    Return JSON format:
    {
      \"suggested_date\": \"YYYY-MM-DD\",
      \"reasoning\": \"Brief explanation\",
      \"confidence\": 0.8,
      \"alternative_dates\": [\"YYYY-MM-DD\", \"YYYY-MM-DD\"]
    }"
  end

  def self.parse_due_date_response(response, card)
    clean_response = response.gsub(/```json\n?|```\n?/, '').strip
    parsed = JSON.parse(clean_response)
    
    {
      suggested_date: Date.parse(parsed["suggested_date"]),
      reasoning: parsed["reasoning"],
      confidence: parsed["confidence"].to_f,
      alternative_dates: parsed["alternative_dates"]&.map { |d| Date.parse(d) } || []
    }
  rescue JSON::ParserError, Date::Error => e
    Rails.logger.warn "Failed to parse AI due date response: #{e.message}"
    fallback_suggestion(card)
  end

  def self.fallback_suggestion(card)
    development_suggestion(card)
  end

  def self.calculate_days_needed(card)
    return 3 unless card.estimated_hours
    
    # Assume 4 productive hours per day
    days = (card.estimated_hours / 4.0).ceil
    
    # Add priority-based urgency
    case card.priority
    when 5 then days # Critical - no buffer
    when 4 then days + 1 # Urgent - small buffer
    when 3 then days + 2 # High - medium buffer
    else days + 3 # Medium/Low - larger buffer
    end
  end

  def self.generate_reasoning(card, base_days, buffer_days)
    reasons = []
    
    case card.priority
    when 5
      reasons << "Critical priority requires immediate attention"
    when 4
      reasons << "Urgent priority with minimal buffer time"
    when 3
      reasons << "High priority with reasonable timeline"
    else
      reasons << "Standard priority with comfortable timeline"
    end
    
    if card.estimated_hours
      if card.estimated_hours > 8
        reasons << "Complex task requiring #{card.estimated_hours} hours"
      elsif card.estimated_hours < 2
        reasons << "Quick task, minimal time needed"
      end
    end
    
    if buffer_days > 0
      reasons << "Includes #{buffer_days} day(s) buffer for revisions"
    end
    
    reasons.join(". ") + "."
  end

  def self.calculate_confidence(card)
    confidence = 0.7 # Base confidence
    
    # Higher confidence with more information
    confidence += 0.1 if card.estimated_hours.present?
    confidence += 0.1 if card.description.present? && card.description.length > 20
    confidence += 0.1 if card.priority.present?
    
    # Lower confidence for very complex or vague tasks
    confidence -= 0.2 if card.estimated_hours && card.estimated_hours > 20
    confidence -= 0.1 if card.description.blank?
    
    [confidence, 1.0].min
  end

  def self.generate_alternatives(base_date, card)
    alternatives = []
    
    # Earlier option (if not critical priority)
    if card.priority != 5
      alternatives << base_date - 2.days
    end
    
    # Later option with more buffer
    alternatives << base_date + 3.days
    
    # Weekend option for flexible tasks
    unless card.priority && card.priority >= 4
      next_weekend = base_date
      next_weekend += 1.day while next_weekend.wday != 0 # Find next Sunday
      alternatives << next_weekend
    end
    
    alternatives.uniq.sort
  end

  def self.generate_balance_recommendations(overloaded_days, underloaded_days)
    recommendations = []
    
    overloaded_days.each do |date, data|
      excess_hours = data[:hours] - 8
      recommendations << {
        type: "overload_warning",
        date: date,
        message: "#{date.strftime('%A, %b %d')} has #{data[:hours].round(1)} hours scheduled (#{excess_hours.round(1)}h over capacity)",
        suggestion: "Consider moving some tasks to a lighter day",
        affected_cards: data[:cards].map(&:id)
      }
    end
    
    if underloaded_days.any? && overloaded_days.any?
      recommendations << {
        type: "rebalance_suggestion",
        message: "You have #{underloaded_days.count} underloaded days that could accommodate moved tasks",
        suggestion: "Consider redistributing tasks for better work-life balance"
      }
    end
    
    recommendations
  end
end
