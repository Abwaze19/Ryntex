class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @user = current_user
    @boards = @user.boards.includes(:lists, lists: :cards)
    
    # Calculate productivity metrics
    @total_boards = @boards.count
    @total_cards = Card.joins(list: :board).where(boards: { user_id: @user.id }).count
    @completed_cards = Card.joins(list: :board)
                           .where(boards: { user_id: @user.id })
                           .where(lists: { title: ['Done', 'Completed', 'Finished'] })
                           .count

    # Time tracking metrics
    @total_time_spent = Card.joins(list: :board)
                            .where(boards: { user_id: @user.id })
                            .sum('cards.time_spent') || 0
    @total_estimated_time = Card.joins(list: :board)
                                .where(boards: { user_id: @user.id })
                                .sum('cards.estimated_hours') || 0
    
    # Revenue metrics
    @total_earned = @total_time_spent * @user.hourly_rate
    @potential_earnings = @total_estimated_time * @user.hourly_rate
    
    # Priority distribution
    @priority_distribution = Card.joins(list: :board)
                                .where(boards: { user_id: @user.id })
                                .group('cards.priority')
                                .count
    
    # Recent activity (last 7 days)
    @recent_cards = Card.joins(list: :board)
                        .where(boards: { user_id: @user.id })
                        .where('cards.updated_at >= ?', 7.days.ago)
                        .order('cards.updated_at DESC')
                        .limit(10)
    
    # Weekly productivity (last 4 weeks)
    @weekly_productivity = calculate_weekly_productivity
    
    # AI usage stats
    @ai_analyzed_cards = Card.joins(list: :board)
                            .where(boards: { user_id: @user.id })
                            .where.not(priority: nil)
                            .count
    @ai_suggested_cards = Card.joins(list: :board)
                             .where(boards: { user_id: @user.id })
                             .where.not(ai_suggestions: nil)
                             .count
  end

  private

  def calculate_weekly_productivity
    weeks = []
    4.times do |i|
      week_start = (i.weeks.ago.beginning_of_week)
      week_end = (i.weeks.ago.end_of_week)
      
      cards_completed = Card.joins(list: :board)
                            .where(boards: { user_id: @user.id })
                            .where(lists: { title: ['Done', 'Completed', 'Finished'] })
                            .where('cards.updated_at BETWEEN ? AND ?', week_start, week_end)
                            .count

      time_spent = Card.joins(list: :board)
                       .where(boards: { user_id: @user.id })
                       .where('cards.updated_at BETWEEN ? AND ?', week_start, week_end)
                       .sum('cards.time_spent') || 0
      
      weeks << {
        week: week_start.strftime('%b %d'),
        cards_completed: cards_completed,
        time_spent: time_spent,
        earnings: time_spent * @user.hourly_rate
      }
    end
    weeks.reverse
  end
end
