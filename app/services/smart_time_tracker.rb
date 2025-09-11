class SmartTimeTracker
  def self.analyze_estimation_accuracy(user)
    return sample_analysis if Rails.env.development?
    
    # Get cards with both estimated and actual time
    cards_with_data = Card.joins(list: :board)
                         .where(boards: { user_id: user.id })
                         .where.not(estimated_hours: nil)
                         .where.not(time_spent: nil)
                         .where('time_spent > 0')
    
    return { accuracy: 'insufficient_data', message: 'Need more completed tasks with time estimates' } if cards_with_data.count < 3
    
    # Calculate accuracy metrics
    accuracy_data = calculate_accuracy_metrics(cards_with_data)
    insights = generate_insights(accuracy_data)
    
    {
      accuracy: accuracy_data[:overall_accuracy],
      total_tasks: cards_with_data.count,
      avg_overrun: accuracy_data[:avg_overrun],
      insights: insights,
      recommendations: generate_recommendations(accuracy_data)
    }
  end
  
  def self.suggest_improved_estimate(card_description, user_historical_data = nil)
    return { estimated_hours: 3.0, confidence: 'medium', reasoning: 'Based on similar tasks' } if Rails.env.development?
    
    # In production, this would use AI to analyze:
    # 1. Task description complexity
    # 2. User's historical accuracy patterns
    # 3. Similar completed tasks
    # 4. Current workload context
    
    base_estimate = analyze_task_complexity(card_description)
    user_multiplier = calculate_user_multiplier(user_historical_data)
    
    adjusted_estimate = base_estimate * user_multiplier
    confidence = calculate_confidence(base_estimate, user_historical_data)
    
    {
      estimated_hours: adjusted_estimate.round(1),
      confidence: confidence,
      reasoning: build_reasoning(base_estimate, user_multiplier, confidence)
    }
  end
  
  def self.track_completion(card)
    return unless card.estimated_hours && card.time_spent
    
    # Calculate variance
    variance = ((card.time_spent - card.estimated_hours) / card.estimated_hours * 100).round
    
    # Store learning data (in production, this would go to a learning database)
    learning_data = {
      task_type: categorize_task(card.title),
      estimated: card.estimated_hours,
      actual: card.time_spent,
      variance: variance,
      complexity_indicators: extract_complexity_indicators(card.description),
      user_id: card.list.board.user_id
    }
    
    # In production: store this data for ML model training
    Rails.logger.info "Time tracking learning: #{learning_data}"
    
    # Return immediate feedback
    {
      variance: variance,
      feedback: generate_feedback(variance),
      learning_note: "Your #{categorize_task(card.title)} tasks tend to #{variance > 0 ? 'take longer' : 'complete faster'} than estimated"
    }
  end
  
  private
  
  def self.sample_analysis
    {
      accuracy: 'good',
      total_tasks: 15,
      avg_overrun: 23,
      insights: [
        'You tend to underestimate design tasks by 30%',
        'Development tasks are usually accurate within 10%',
        'Testing phases often take 40% longer than expected'
      ],
      recommendations: [
        'Add 30% buffer to design estimates',
        'Break down complex tasks into smaller pieces',
        'Consider client feedback cycles in estimates'
      ]
    }
  end
  
  def self.calculate_accuracy_metrics(cards)
    variances = cards.map do |card|
      ((card.time_spent - card.estimated_hours) / card.estimated_hours * 100).round
    end
    
    avg_overrun = variances.sum.to_f / variances.count
    accuracy_score = calculate_accuracy_score(variances)
    
    {
      avg_overrun: avg_overrun,
      overall_accuracy: accuracy_score,
      variance_distribution: variances
    }
  end
  
  def self.calculate_accuracy_score(variances)
    # Calculate how often estimates are within 20% of actual
    accurate_estimates = variances.count { |v| v.abs <= 20 }
    accuracy_percentage = (accurate_estimates.to_f / variances.count * 100).round
    
    case accuracy_percentage
    when 80..100 then 'excellent'
    when 60..79 then 'good'
    when 40..59 then 'fair'
    else 'needs_improvement'
    end
  end
  
  def self.generate_insights(accuracy_data)
    insights = []
    
    if accuracy_data[:avg_overrun] > 25
      insights << 'Tasks consistently take longer than estimated'
    elsif accuracy_data[:avg_overrun] < -10
      insights << 'You tend to overestimate task duration'
    end
    
    insights << 'Consider breaking large tasks into smaller estimates' if accuracy_data[:avg_overrun] > 50
    insights
  end
  
  def self.generate_recommendations(accuracy_data)
    recommendations = []
    
    case accuracy_data[:overall_accuracy]
    when 'needs_improvement'
      recommendations << 'Try estimating in smaller increments (0.5h blocks)'
      recommendations << 'Track time more frequently during tasks'
    when 'fair'
      recommendations << 'Add 20% buffer to estimates for client revisions'
    when 'good'
      recommendations << 'Your estimates are solid - trust your instincts'
    when 'excellent'
      recommendations << 'Great estimation skills! Consider mentoring others'
    end
    
    recommendations
  end
  
  def self.analyze_task_complexity(description)
    # Simple heuristic - in production would use AI
    word_count = description.to_s.split.count
    
    case word_count
    when 0..10 then 1.0
    when 11..25 then 2.5
    when 26..50 then 4.0
    else 6.0
    end
  end
  
  def self.calculate_user_multiplier(historical_data)
    return 1.2 unless historical_data # Default slight overestimate for new users
    
    # In production: analyze user's historical accuracy
    1.0
  end
  
  def self.calculate_confidence(base_estimate, historical_data)
    return 'medium' unless historical_data
    
    # In production: calculate based on similar task history
    'medium'
  end
  
  def self.build_reasoning(base_estimate, multiplier, confidence)
    "Estimated #{base_estimate}h based on task complexity, adjusted by #{(multiplier * 100).round}% for your work patterns"
  end
  
  def self.categorize_task(title)
    title_lower = title.to_s.downcase
    
    return 'design' if title_lower.match?(/design|ui|ux|mockup|wireframe/)
    return 'development' if title_lower.match?(/code|develop|build|implement|program/)
    return 'testing' if title_lower.match?(/test|debug|fix|qa/)
    return 'planning' if title_lower.match?(/plan|research|analyze|meeting/)
    
    'general'
  end
  
  def self.extract_complexity_indicators(description)
    indicators = []
    desc = description.to_s.downcase
    
    indicators << 'integration' if desc.match?(/integrat|api|connect/)
    indicators << 'responsive' if desc.match?(/mobile|responsive|device/)
    indicators << 'complex_logic' if desc.match?(/algorithm|complex|calculation/)
    indicators << 'client_facing' if desc.match?(/client|customer|user/)
    
    indicators
  end
  
  def self.generate_feedback(variance)
    case variance
    when -50..-20
      "Great! You completed this faster than expected. Consider if your estimates are too conservative."
    when -19..19
      "Excellent estimation! You're right on target."
    when 20..50
      "Took a bit longer than expected. Consider factors like interruptions or scope creep."
    else
      "Significantly over estimate. Break down complex tasks into smaller pieces for better accuracy."
    end
  end
end
