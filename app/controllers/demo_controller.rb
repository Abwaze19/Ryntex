class DemoController < ApplicationController
  before_action :authenticate_user!
  
  def create_demo_data
    return redirect_to root_path, alert: "Demo data only available in development" unless Rails.env.development?
    
    board = current_user.boards.first
    return redirect_to root_path, alert: "No board found" unless board
    
    # Clear existing cards
    board.lists.each { |list| list.cards.destroy_all }
    
    # Ensure we have the basic lists
    todo_list = board.lists.find_or_create_by(title: "To Do")
    in_progress_list = board.lists.find_or_create_by(title: "In Progress") 
    done_list = board.lists.find_or_create_by(title: "Done")
    
    # Add diverse sample cards to To Do
    todo_cards = [
      {
        title: "Design Landing Page",
        description: "Create a modern, responsive landing page with hero section, features, and call-to-action buttons. Include mobile optimization and accessibility features.",
        priority: 4,
        estimated_hours: 8,
        due_date: 3.days.from_now
      },
      {
        title: "Implement User Authentication",
        description: "Set up secure user registration and login system with email verification and password reset functionality.",
        priority: 5,
        estimated_hours: 12,
        due_date: 5.days.from_now
      },
      {
        title: "Write API Documentation", 
        description: "Create comprehensive API documentation with examples and integration guides for developers.",
        priority: 3,
        estimated_hours: 6,
        due_date: 7.days.from_now
      },
      {
        title: "Setup Database Schema",
        description: "Design and implement the database schema with proper relationships and indexes for optimal performance.",
        priority: 5,
        estimated_hours: 4,
        due_date: 2.days.from_now
      },
      {
        title: "Create Marketing Materials",
        description: "Design brochures, social media graphics, and promotional content for the product launch campaign.",
        priority: 2,
        estimated_hours: 10,
        due_date: 10.days.from_now
      },
      {
        title: "Conduct User Testing",
        description: "Organize and conduct user testing sessions to gather feedback on usability and user experience improvements.",
        priority: 3,
        estimated_hours: 8
        # No due date to show AI suggestion button
      },
      {
        title: "Security Audit",
        description: "Perform comprehensive security audit including penetration testing and vulnerability assessment.",
        # No priority to show AI suggestion button
        estimated_hours: 15,
        due_date: 4.days.from_now
      },
      {
        title: "Performance Optimization",
        description: "Analyze and optimize application performance including database queries, caching, and frontend optimizations.",
        priority: 4,
        estimated_hours: 6,
        due_date: 6.days.from_now
      }
    ]
    
    todo_cards.each_with_index do |card_data, index|
      todo_list.cards.create!(
        title: card_data[:title],
        description: card_data[:description],
        priority: card_data[:priority],
        estimated_hours: card_data[:estimated_hours],
        due_date: card_data[:due_date],
        position: index + 1
      )
    end
    
    # Add cards to In Progress
    in_progress_cards = [
      {
        title: "Mobile App Development",
        description: "Develop native mobile application for iOS and Android platforms with cross-platform compatibility.",
        priority: 4,
        estimated_hours: 20,
        due_date: 14.days.from_now,
        time_spent: 8
      },
      {
        title: "Payment Integration", 
        description: "Integrate payment gateway with support for credit cards, PayPal, and digital wallets.",
        priority: 5,
        estimated_hours: 10,
        due_date: 5.days.from_now,
        time_spent: 3
      }
    ]
    
    in_progress_cards.each_with_index do |card_data, index|
      in_progress_list.cards.create!(
        title: card_data[:title],
        description: card_data[:description],
        priority: card_data[:priority],
        estimated_hours: card_data[:estimated_hours],
        due_date: card_data[:due_date],
        time_spent: card_data[:time_spent],
        position: index + 1
      )
    end
    
    # Add completed cards
    done_cards = [
      {
        title: "Project Planning",
        description: "Complete project planning with timeline, milestones, and resource allocation.",
        priority: 3,
        estimated_hours: 4,
        due_date: 2.days.ago,
        time_spent: 4
      },
      {
        title: "Initial Wireframes",
        description: "Create initial wireframes and user flow diagrams for the application interface.",
        priority: 3,
        estimated_hours: 6,
        due_date: 5.days.ago,
        time_spent: 6
      }
    ]
    
    done_cards.each_with_index do |card_data, index|
      done_list.cards.create!(
        title: card_data[:title],
        description: card_data[:description],
        priority: card_data[:priority],
        estimated_hours: card_data[:estimated_hours],
        due_date: card_data[:due_date],
        time_spent: card_data[:time_spent],
        position: index + 1
      )
    end
    
    redirect_to board, notice: "🎉 Sample cards added! Hover cards to see action buttons, double-click titles to edit, try AI features!"
  end
end
