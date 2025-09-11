class OnboardingController < ApplicationController
  before_action :authenticate_user!

  def show
    # Show onboarding if user has no boards
    redirect_to boards_path if current_user.boards.exists?
  end

  def complete
    # Create a sample board with AI template
    board = current_user.boards.create!(title: "My First Project")
    
    # Add a sample template
    TaskTemplateService.create_from_template(board, "web_development")
    
    redirect_to board, notice: "🎉 Welcome! Your sample project is ready. Try the AI features!"
  end
end
