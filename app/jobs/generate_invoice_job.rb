class GenerateInvoiceJob < ApplicationJob
  queue_as :default

  def perform(board_id, user_id)
    board = Board.find(board_id)
    return unless board.user_id == user_id
    path = InvoiceService.new.generate_invoice(board)
    # Broadcast a flash or notification could be implemented; for now, touch board to trigger UI refresh patterns
    board.update_column(:updated_at, Time.current)
    Rails.logger.info("Invoice generated at #{path}")
  end
end


