module ApplicationHelper
  def health_score_color(score)
    if score >= 80
      "text-green-600 dark:text-green-400"
    elsif score >= 60
      "text-yellow-600 dark:text-yellow-400"
    else
      "text-red-600 dark:text-red-400"
    end
  end
  
  def status_bg_color(status)
    case status
    when "on_track", "good", "under_budget"
      "bg-green-50 dark:bg-green-900/20 border border-green-200 dark:border-green-700"
    when "medium_risk", "should_update", "near_budget", "unknown"
      "bg-yellow-50 dark:bg-yellow-900/20 border border-yellow-200 dark:border-yellow-700"
    when "high_risk", "needs_attention", "over_budget"
      "bg-red-50 dark:bg-red-900/20 border border-red-200 dark:border-red-700"
    else
      "bg-gray-50 dark:bg-gray-700 border border-gray-200 dark:border-gray-600"
    end
  end
  
  def status_text_color(status)
    case status
    when "on_track", "good", "under_budget"
      "text-green-600 dark:text-green-400"
    when "medium_risk", "should_update", "near_budget", "unknown"
      "text-yellow-600 dark:text-yellow-400"
    when "high_risk", "needs_attention", "over_budget"
      "text-red-600 dark:text-red-400"
    else
      "text-gray-600 dark:text-gray-400"
    end
  end
  
  def notification_bg_class(priority)
    case priority
    when 'high'
      "bg-red-50 dark:bg-red-900/20"
    when 'medium'
      "bg-yellow-50 dark:bg-yellow-900/20"
    when 'positive'
      "bg-green-50 dark:bg-green-900/20"
    else
      "bg-blue-50 dark:bg-blue-900/20"
    end
  end
  
  def notification_border_class(priority)
    case priority
    when 'high'
      "border-red-200 dark:border-red-700"
    when 'medium'
      "border-yellow-200 dark:border-yellow-700"
    when 'positive'
      "border-green-200 dark:border-green-700"
    else
      "border-blue-200 dark:border-blue-700"
    end
  end
end
