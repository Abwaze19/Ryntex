class InvoicesController < ApplicationController
  before_action :set_board
  before_action :authorize_board

  def show
    # Generate invoice data for preview
    @invoice_data = generate_invoice_data
    @hourly_rate = current_user.hourly_rate || 50.0
  end

  def download
    # Generate and download the actual PDF
    begin
      invoice_path = InvoiceService.new.generate_invoice(@board)
      send_file invoice_path, 
                filename: "invoice-#{@board.id}-#{Date.current.strftime('%Y%m%d')}.pdf",
                type: 'application/pdf',
                disposition: 'attachment'
    rescue => e
      redirect_to @board, alert: "Failed to generate invoice: #{e.message}"
    end
  end

  private

  def set_board
    @board = Board.find(params[:board_id])
  end

  def authorize_board
    authorize @board
  end

  def generate_invoice_data
    user = @board.user
    rate = user.hourly_rate || 50.0

    # Define done as cards in a list titled "Done"
    done_list_ids = @board.lists.where("LOWER(title) = ?", "done").pluck(:id)
    cards = Card.where(list_id: done_list_ids)

    items = cards.map do |card|
      hours = (card.time_spent || 0)
      amount = hours.to_f * rate.to_f
      {
        name: card.title.to_s,
        quantity: hours,
        unit: "h",
        price: rate.to_f,
        amount: amount,
        description: card.description
      }
    end

    total = items.sum { |i| i[:amount] }

    {
      number: "INV-#{@board.id}-#{Time.now.to_i}",
      provider_name: user.email,
      purchaser_name: "Client",
      issue_date: Date.today,
      due_date: Date.today + 14,
      total: total,
      items: items
    }
  end
end
