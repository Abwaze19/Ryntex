class InvoiceService
  # Builds a simple PDF invoice from cards in the "Done" list.
  # Uses InvoicePrinter; adjust provider/purchaser fields to match your business.
  def generate_invoice(board)
    user = board.user
    rate = user.hourly_rate || 50.0

    # Define done as cards in a list titled "Done"
    done_list_ids = board.lists.where("LOWER(title) = ?", "done").pluck(:id)
    cards = Card.where(list_id: done_list_ids)

    items = cards.map do |card|
      hours = (card.time_spent || 0)
      amount = hours.to_f * rate.to_f
      {
        name: card.title.to_s,
        quantity: hours,
        unit: "h",
        price: rate.to_f,
        amount: amount
      }
    end

    total = items.sum { |i| i[:amount] }

    invoice = InvoicePrinter::Document.new(
      number: "INV-#{board.id}-#{Time.now.to_i}",
      provider_name: user.email,
      purchaser_name: "Client",
      issue_date: Date.today,
      due_date: Date.today + 14,
      total: sprintf("%.2f", total),
      items: items.map do |i|
        InvoicePrinter::Document::Item.new(
          name: i[:name],
          quantity: i[:quantity],
          unit: i[:unit],
          price: sprintf("%.2f", i[:price]),
          amount: sprintf("%.2f", i[:amount])
        )
      end
    )

    dir = Rails.root.join("tmp", "invoices")
    FileUtils.mkdir_p(dir)
    path = dir.join("invoice-#{invoice.number}.pdf")
    InvoicePrinter.print(
      document: invoice,
      file_name: path.to_s
    )
    path.to_s
  end
end


