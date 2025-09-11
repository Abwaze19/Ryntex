class Card < ApplicationRecord
  belongs_to :list

  acts_as_list scope: :list

  broadcasts_to :list

  # Encrypted attributes (Lockbox) - Temporarily disabled for development
  # encrypts :description
  # encrypts :ai_suggestions
  # encrypts :notes

  # Validations
  validates :priority, inclusion: { in: 1..5 }, allow_nil: true
  validates :estimated_hours, numericality: { greater_than: 0, less_than: 1000 }, allow_nil: true

  # Scopes
  scope :high_priority, -> { where(priority: 4..5) }
  scope :by_priority, -> { order(priority: :desc, position: :asc) }

  # Callbacks
  after_update :track_completion_learning, if: :moved_to_done?

  # Helper methods
  def priority_stars
    return "☆☆☆☆☆" if priority.nil?
    "★" * priority + "☆" * (5 - priority)
  end

  def estimated_hours_display
    return "Not estimated" if estimated_hours.nil?
    "#{estimated_hours}h"
  end
  
  def total_value
    return 0 unless estimated_hours && list.board.user.hourly_rate
    estimated_hours * list.board.user.hourly_rate
  end
  
  def estimation_accuracy
    return nil unless estimated_hours && time_spent && time_spent > 0
    
    variance = ((time_spent - estimated_hours) / estimated_hours * 100).round
    {
      variance_percentage: variance,
      status: accuracy_status(variance),
      feedback: accuracy_feedback(variance)
    }
  end
  
  private
  
  def moved_to_done?
    saved_change_to_list_id? && list&.title&.downcase&.in?(['done', 'completed', 'finished'])
  end
  
  def track_completion_learning
    return unless estimated_hours && time_spent
    
    # Track learning data for future estimates
    learning_result = SmartTimeTracker.track_completion(self)
    Rails.logger.info "Card #{id} completion tracked: #{learning_result}"
  rescue => e
    Rails.logger.error "Smart time tracking failed: #{e.message}"
  end
  
  def accuracy_status(variance)
    case variance.abs
    when 0..10 then 'excellent'
    when 11..25 then 'good'
    when 26..50 then 'fair'
    else 'poor'
    end
  end
  
  def accuracy_feedback(variance)
    case variance
    when -50..-20 then 'Completed faster than expected'
    when -19..19 then 'Right on target!'
    when 20..50 then 'Took longer than expected'
    else 'Significantly over estimate'
    end
  end
end
