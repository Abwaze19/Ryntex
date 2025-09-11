class ListsController < ApplicationController
  before_action :set_list, only: %i[ show edit update destroy ]
  before_action :set_board, only: %i[ new create ]
  before_action :set_list_for_move, only: %i[ move ]


  # GET /lists/1 or /lists/1.json
  def show
    authorize @list
  end

  # GET /lists/new
  def new
    @list = @board.lists.build
    authorize @list
  end

  # GET /lists/1/edit
  def edit
  end

  # POST /lists or /lists.json
  def create
    @list = @board.lists.build(list_params)
    authorize @list

    respond_to do |format|
      if @list.save
        format.html { redirect_to @board, notice: "List was successfully created." }
        format.json { render :show, status: :created, location: [ @board, @list ] }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @list.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /lists/1 or /lists/1.json
  def update
    authorize @list
    respond_to do |format|
      if @list.update(list_params)
        format.html { redirect_to @list.board, notice: "List was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: [ @list.board, @list ] }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @list.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /lists/1 or /lists/1.json
  def destroy
    authorize @list
    @list.destroy!

    respond_to do |format|
      format.html { redirect_to board_path(@list.board), notice: "List was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # POST /boards/:board_id/lists/:id/move
  def move
    authorize @list
    new_position = params.expect(:position)
    @list.insert_at(new_position)
    respond_to do |format|
      format.turbo_stream
      format.json { head :no_content }
      format.html { redirect_to @list.board }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_list
      @list = List.find(params.expect(:id))
    end

    def set_list_for_move
      @list = List.find(params.expect(:id))
    end

    def set_board
      @board = Board.find(params.expect(:board_id))
    end

    # Only allow a list of trusted parameters through.
    def list_params
      params.expect(list: [ :title, :position, :board_id ])
    end
end
