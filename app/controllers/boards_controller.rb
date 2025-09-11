class BoardsController < ApplicationController
  before_action :set_board, only: %i[ show edit update destroy generate_client_update health_check create_from_template create_from_custom_template suggest_project_timeline smart_issue_sync ]
  before_action :set_board_for_import, only: %i[ import create_import ]
  before_action :set_board_for_generate_invoice, only: %i[ generate_invoice ]

  # GET /boards or /boards.json
  def index
    @boards = policy_scope(Board)
    
    # Redirect new users to onboarding
    if @boards.empty?
      redirect_to onboarding_path
      return
    end
  end

  # GET /boards/1 or /boards/1.json
  def show
    authorize @board
  end

  # GET /boards/new
  def new
    @board = Board.new
    @templates = TaskTemplateService.available_templates
    authorize @board
  end

  # GET /boards/1/edit
  def edit
  end

  # POST /boards or /boards.json
  def create
    @board = current_user.boards.build(board_params)
    authorize @board

    respond_to do |format|
      if @board.save
        # Track board creation
        UserMetric.track(current_user, 'board_created', { board_id: @board.id }) rescue nil
        
        # Apply template if selected
        if params[:template_key].present?
          TaskTemplateService.create_from_template(@board, params[:template_key])
          UserMetric.track(current_user, 'ai_template_used', { template: params[:template_key] }) rescue nil
          format.html { redirect_to @board, notice: "Board created with #{TaskTemplateService::TEMPLATES[params[:template_key]][:name]} template!" }
        else
          format.html { redirect_to @board, notice: "Board was successfully created." }
        end
        format.json { render :show, status: :created, location: @board }
      else
        @templates = TaskTemplateService.available_templates
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @board.errors, status: :unprocessable_entity }
      end
    end
  end

  # POST /boards/1/create_from_template
  def create_from_template
    authorize @board, :update?
    
    if params[:template_key].present?
      success = TaskTemplateService.create_from_template(@board, params[:template_key])
      if success
        redirect_to @board, notice: "Tasks added from template!"
      else
        redirect_to @board, alert: "Template not found."
      end
    else
      redirect_to @board, alert: "No template selected."
    end
  end
  
  # POST /boards/1/create_from_custom_template
  def create_from_custom_template
    authorize @board, :update?
    
    if params[:project_description].present?
      success = TaskTemplateService.create_from_custom_template(@board, params[:project_description])
      if success
        redirect_to @board, notice: "AI-generated tasks added to your board! 🤖"
      else
        redirect_to @board, alert: "Failed to generate custom template. Please try again."
      end
    else
      redirect_to @board, alert: "Please describe your project."
    end
  end

  # POST /boards/1/generate_client_update
  def generate_client_update
    authorize @board, :update?
    
    begin
      @client_update = ClientUpdateService.generate_progress_update(@board)
      UserMetric.track(current_user, 'client_update_generated', { board_id: @board.id }) rescue nil
      respond_to do |format|
        format.html { redirect_to @board, notice: "Client update generated!" }
        format.turbo_stream
      end
    rescue StandardError
      respond_to do |format|
        format.html { redirect_to @board, alert: "Could not generate client update." }
        format.turbo_stream { redirect_to @board, alert: "Could not generate client update." }
      end
    end
  end
  
  # POST /boards/1/suggest_project_timeline
  def suggest_project_timeline
    authorize @board, :update?
    
    begin
      @timeline_suggestions = SmartDueDateService.suggest_project_timeline(@board)
      @workload_analysis = SmartDueDateService.analyze_workload_balance(current_user)
      
      respond_to do |format|
        format.html { redirect_to @board, notice: "Smart timeline suggestions generated! 📅" }
        format.turbo_stream
        format.json { render json: { timeline: @timeline_suggestions, workload: @workload_analysis } }
      end
    rescue StandardError => e
      Rails.logger.error "Timeline suggestion failed: #{e.message}"
      respond_to do |format|
        format.html { redirect_to @board, alert: "Could not generate timeline suggestions. Please try again." }
        format.turbo_stream { redirect_to @board, alert: "Timeline suggestions unavailable." }
        format.json { render json: { error: "Timeline suggestions unavailable" }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /boards/1 or /boards/1.json
  def update
    authorize @board
    respond_to do |format|
      if @board.update(board_params)
        format.html { redirect_to @board, notice: "Board was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @board }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @board.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /boards/1 or /boards/1.json
  def destroy
    authorize @board
    @board.destroy!

    respond_to do |format|
      format.html { redirect_to boards_path, notice: "Board was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # GET /boards/:id/import
  def import
    authorize @board
  end

  # POST /boards/:id/import
  def create_import
    authorize @board
    repo = params.expect(:repo)
    begin
      issues = GithubIntegrationService.new(current_user).fetch_issues(repo)
      ActiveRecord::Base.transaction do
        issues.each_with_index do |issue, idx|
          list = @board.lists.first || @board.lists.create!(title: "Imported", position: 1)
          list.cards.create!(title: issue[:title], description: issue[:body], position: idx + 1)
        end
      end
      PrioritizeTasksJob.perform_later(@board.id, current_user.id)
      redirect_to @board, notice: "Imported issues and prioritization enqueued."
    rescue => e
      message = e.message.include?("Invalid GitHub token") ? "Invalid GitHub token." : (e.message.include?("limit") ? "GitHub API limit reached, try later." : "Import failed.")
      redirect_to @board, alert: message
    end
  end

  def generate_invoice
    authorize @board
    
    # Check if there are any completed tasks
    done_list_ids = @board.lists.where("LOWER(title) = ?", "done").pluck(:id)
    completed_cards = Card.where(list_id: done_list_ids)
    
    if completed_cards.empty?
      redirect_to @board, alert: "No completed tasks found. Move tasks to a 'Done' list to generate an invoice."
      return
    end
    
    GenerateInvoiceJob.perform_later(@board.id, current_user.id)
    redirect_to @board, notice: "Invoice ready! Check the preview below or download the PDF."
  end

  def health_check
    authorize @board, :show?
    
    begin
      @health_data = ProjectHealthService.analyze(@board)
      UserMetric.track(current_user, 'health_check_used', { board_id: @board.id }) rescue nil
      
      respond_to do |format|
        format.json { render json: @health_data }
        format.turbo_stream
      end
    rescue StandardError => e
      respond_to do |format|
        format.json { render json: { error: "Health check unavailable" }, status: :service_unavailable }
        format.turbo_stream { render turbo_stream: turbo_stream.update("health-check-results", "<div class='text-red-500'>Health check unavailable</div>") }
      end
    end
  end

  # Smart Issue Sync - One-click GitHub integration
  def smart_issue_sync
    authorize @board, :update?
    
    repo_name = params[:repo_name]
    if repo_name.blank?
      redirect_to @board, alert: "Repository name is required"
      return
    end
    
    begin
      github_service = GithubIntegrationService.new(current_user)
      synced_cards = github_service.sync_issues_to_board(repo_name, @board)
      
      UserMetric.track(current_user, 'smart_issue_sync_used', { 
        board_id: @board.id, 
        repo_name: repo_name,
        cards_synced: synced_cards.count 
      }) rescue nil
      
      if synced_cards.any?
        redirect_to @board, notice: "Successfully synced #{synced_cards.count} issues from #{repo_name} with AI enhancement!"
      else
        redirect_to @board, notice: "No new issues to sync from #{repo_name}"
      end
    rescue => e
      Rails.logger.error "Smart Issue Sync failed: #{e.message}"
      redirect_to @board, alert: "Failed to sync issues: #{e.message}"
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_board
      @board = Board.find(params.expect(:id))
    end

    def set_board_for_import
      @board = Board.find(params.expect(:id))
    end

    def set_board_for_generate_invoice
      @board = Board.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def board_params
      params.expect(board: [ :title ])
    end
end
