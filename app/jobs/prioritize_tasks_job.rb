class PrioritizeTasksJob < ApplicationJob
  queue_as :default

  # Reorders cards across all lists in a board based on AI output.
  def perform(board_id, user_id)
    board = Board.find(board_id)
    return unless board.user_id == user_id

    cards = Card.joins(list: :board).where(lists: { board_id: board.id }).order(:id)
    service = AiAgentService.new

    begin
      id_order = service.prioritize_tasks(cards)
      return if id_order.blank?

      # Reposition cards within their current list order as a global priority by updating position sequentially within each list.
      # We'll compute a global order and then assign incremental positions, list-by-list, preserving list boundaries.
      id_to_card = cards.index_by(&:id)
      list_to_cards_in_order = Hash.new { |h, k| h[k] = [] }
      id_order.each do |cid|
        card = id_to_card[cid]
        next unless card
        list_to_cards_in_order[card.list_id] << card
      end

      ActiveRecord::Base.transaction do
        list_to_cards_in_order.each do |list_id, ordered_cards|
          ordered_cards.each_with_index do |card, idx|
            card.insert_at(idx + 1)
          end
        end
      end

      # Broadcast a Turbo Stream refresh by touching the board so model broadcasts fire
      board.touch
    rescue StandardError
      # Intentionally swallow errors; UI will show failure via controller if needed
      # Could log minimal error without payloads
    end
  end
end


