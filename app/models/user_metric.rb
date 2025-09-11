class UserMetric < ApplicationRecord
  belongs_to :user

  # Simple metrics tracking for MVP insights
  METRIC_TYPES = %w[
    board_created
    ai_analysis_used
    ai_template_used
    client_update_generated
    task_completed
    invoice_generated
    smart_issue_sync_used
    health_check_used
  ].freeze

  validates :metric_type, inclusion: { in: METRIC_TYPES }

  scope :for_type, ->(type) { where(metric_type: type) }
  scope :recent, -> { where('created_at >= ?', 7.days.ago) }

  def self.track(user, metric_type, metadata = {})
    return unless user && METRIC_TYPES.include?(metric_type.to_s)
    
    create!(
      user: user,
      metric_type: metric_type.to_s,
      metadata: metadata
    )
  rescue StandardError => e
    Rails.logger.info "UserMetric tracking failed: #{e.message}" if Rails.env.development?
    nil # Fail silently - metrics shouldn't break the app
  end

  def self.engagement_score(user)
    return 0 unless user

    metrics = user.user_metrics.recent
    score = 0
    
    # Weight different actions for engagement scoring
    score += metrics.for_type('ai_analysis_used').count * 3
    score += metrics.for_type('ai_template_used').count * 2
    score += metrics.for_type('client_update_generated').count * 4
    score += metrics.for_type('smart_issue_sync_used').count * 3
    score += metrics.for_type('task_completed').count * 1
    score += metrics.for_type('board_created').count * 2
    
    score
  end
end
