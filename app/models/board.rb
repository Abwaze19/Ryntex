class Board < ApplicationRecord
  belongs_to :user
  has_many :lists, -> { order(position: :asc) }, dependent: :destroy

  # Broadcasts for Turbo Streams when lists change within a board
  broadcasts
end
