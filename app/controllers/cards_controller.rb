class CardsController < ApplicationController
  before_action :set_card, only: %i[ show edit update destroy ]
  before_action :set_card_for_move, only: %i[ move ]
  before_action :set_board_for_prioritize, only: %i[ prioritize ]
  before_action :set_card_for_suggest, only: %i[ suggest suggest_due_date apply_suggested_due_date ]


  # GET /cards/1 or /cards/1.json
  def show
    authorize @card
  end

  # GET /cards/new
  def new
    @list = List.find(params[:list_id]) if params[:list_id]
    @board = @list.board if @list
    @card = @list ? @list.cards.build : Card.new
    authorize @card
  end

  # GET /cards/1/edit
  def edit
  end

  # POST /cards or /cards.json
  def create
    @card = Card.new(card_params)
    authorize @card

    respond_to do |format|
      if @card.save
        format.html { redirect_to @card.list.board, notice: "Card was successfully created." }
        format.json { render :show, status: :created, location: [@card.list.board, @card.list, @card] }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @card.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /cards/1 or /cards/1.json
  def update
    authorize @card
    respond_to do |format|
      if @card.update(card_params)
        format.html { redirect_to @card.list.board, notice: "Card was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: [@card.list.board, @card.list, @card] }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @card.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /cards/1 or /cards/1.json
  def destroy
    authorize @card
    board = @card.list.board
    @card.destroy!

    respond_to do |format|
      format.html { redirect_to board, notice: "Card was successfully deleted.", status: :see_other }
      format.turbo_stream { head :no_content }
      format.json { head :no_content }
    end
  end

  # POST /boards/:board_id/lists/:list_id/cards/:id/move
  def move
    authorize @card
    new_position = params.expect(:position)
    new_list_id = params[:list_id_target]
    ActiveRecord::Base.transaction do
      if new_list_id.present? && new_list_id.to_i != @card.list_id
        @card.update!(list_id: new_list_id)
      end
      @card.insert_at(new_position)
    end
    respond_to do |format|
      format.turbo_stream
      format.json { head :no_content }
      format.html { redirect_to @card.list.board }
    end
  end
  def suggest
    authorize @card.list.board, :update?
    if @card.description.blank?
      respond_to do |format|
        format.html { redirect_to @card, alert: "Add a description before requesting AI suggestions." }
        format.turbo_stream { redirect_to @card, alert: "Add a description before requesting AI suggestions." }
      end
      return
    end

    begin
      service = AiAgentService.new
      suggestions = service.suggest_improvements(@card.description.to_s)
      @card.update!(ai_suggestions: suggestions)
      respond_to do |format|
        format.html { redirect_to @card, notice: "AI suggestions ready." }
        format.turbo_stream
      end
    rescue StandardError
      respond_to do |format|
        format.html { redirect_to @card, alert: "AI suggestions unavailable." }
        format.turbo_stream { redirect_to @card, alert: "AI suggestions unavailable." }
      end
    end
  end

  def analyze
    authorize @card.list.board, :update?
    if @card.description.blank?
      respond_to do |format|
        format.html { redirect_to @card, alert: "Add a description before requesting AI analysis." }
        format.turbo_stream { redirect_to @card, alert: "Add a description before requesting AI analysis." }
      end
      return
    end

    begin
      service = AiAgentService.new
      analysis = service.analyze_task(@card.description.to_s)
      @card.update!(
        priority: analysis[:priority],
        estimated_hours: analysis[:estimated_hours],
        ai_suggestions: analysis[:reasoning]
      )
      respond_to do |format|
        format.html { redirect_to @card, notice: "AI analysis complete! Priority: #{@card.priority_stars}, Estimated: #{@card.estimated_hours_display}" }
        format.turbo_stream
      end
    rescue StandardError
      respond_to do |format|
        format.html { redirect_to @card, alert: "AI analysis unavailable." }
        format.turbo_stream { redirect_to @card, alert: "AI analysis unavailable." }
      end
    end
  end

  def suggest_subtasks
    authorize @card.list.board, :update?
    if @card.description.blank?
      respond_to do |format|
        format.html { redirect_to @card, alert: "Add a description before requesting subtasks." }
        format.turbo_stream { redirect_to @card, alert: "Add a description before requesting subtasks." }
      end
      return
    end

    begin
      service = AiAgentService.new
      subtasks = service.suggest_subtasks(@card.description.to_s)
      subtasks_text = subtasks.map.with_index(1) { |task, i| "#{i}. #{task}" }.join("\n")
      @card.update!(ai_suggestions: "Suggested Subtasks:\n\n#{subtasks_text}")
      respond_to do |format|
        format.html { redirect_to @card, notice: "AI subtasks generated!" }
        format.turbo_stream
      end
    rescue StandardError
      respond_to do |format|
        format.html { redirect_to @card, alert: "AI subtasks unavailable." }
        format.turbo_stream { redirect_to @card, alert: "AI subtasks unavailable." }
      end
    end
  end

  def suggest_due_date
    authorize @card.list.board, :update?
    
    begin
      # Get context for better suggestions
      context = {
        other_tasks_count: @card.list.cards.count,
        board_workload: @card.list.board.lists.joins(:cards).count
      }
      
      suggestion = SmartDueDateService.suggest_due_date(@card, context)
      
      # Store the suggestion data for the user to review
      @suggestion = suggestion
      
      respond_to do |format|
        format.html { redirect_to @card, notice: "Smart due date suggested: #{suggestion[:suggested_date].strftime('%B %d, %Y')}. #{suggestion[:reasoning]}" }
        format.turbo_stream
        format.json { render json: suggestion }
      end
    rescue StandardError => e
      Rails.logger.error "Due date suggestion failed: #{e.message}"
      respond_to do |format|
        format.html { redirect_to @card, alert: "Due date suggestion unavailable. Please try again." }
        format.turbo_stream { redirect_to @card, alert: "Due date suggestion unavailable." }
        format.json { render json: { error: "Suggestion unavailable" }, status: :unprocessable_entity }
      end
    end
  end
  
  # POST /boards/:board_id/lists/:list_id/cards/:id/apply_suggested_due_date
  def apply_suggested_due_date
    authorize @card.list.board, :update?
    
    if params[:suggested_date].present?
      begin
        new_due_date = Date.parse(params[:suggested_date])
        @card.update!(due_date: new_due_date)
        
        respond_to do |format|
          format.html { redirect_to @card.list.board, notice: "Due date updated to #{new_due_date.strftime('%B %d, %Y')} 📅" }
          format.turbo_stream
          format.json { render json: { success: true, due_date: new_due_date } }
        end
      rescue Date::Error
        respond_to do |format|
          format.html { redirect_to @card, alert: "Invalid date format." }
          format.turbo_stream { redirect_to @card, alert: "Invalid date format." }
          format.json { render json: { error: "Invalid date" }, status: :unprocessable_entity }
        end
      end
    else
      respond_to do |format|
        format.html { redirect_to @card, alert: "No date provided." }
        format.turbo_stream { redirect_to @card, alert: "No date provided." }
        format.json { render json: { error: "No date provided" }, status: :unprocessable_entity }
      end
    end
  end

  # POST /boards/:id/prioritize
  def prioritize
    authorize @board, :update?
    PrioritizeTasksJob.perform_later(@board.id, current_user.id)
    respond_to do |format|
      format.html { redirect_to @board, notice: "AI is prioritizing tasks..." }
      format.turbo_stream { redirect_to @board, notice: "AI is prioritizing tasks..." }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_card
      @card = Card.find(params.expect(:id))
    end

    def set_card_for_move
      @card = Card.find(params.expect(:id))
    end

    def set_board_for_prioritize
      @board = Board.find(params.expect(:id))
    end

    def set_card_for_suggest
      @card = Card.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def card_params
      params.expect(card: [ :title, :description, :position, :due_date, :list_id, :priority, :estimated_hours, :time_spent, :notes ])
    end
end
