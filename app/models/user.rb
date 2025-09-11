class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :boards, dependent: :destroy
  has_many :user_metrics, dependent: :destroy

  # Encrypted GitHub token for production security
  encrypts :github_token
  
  # Validation for hourly rate
  validates :hourly_rate, presence: true, numericality: { greater_than: 0 }
end
