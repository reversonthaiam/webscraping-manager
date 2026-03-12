class Task < ApplicationRecord
  validates :title, presence: true
  validates :url, presence: true
  validates :user_id, presence: true
  validates :status, inclusion: { in: %w[pendente processando concluida falha] }

  before_validation :set_default_status

  private

  def set_default_status
    self.status ||= "pendente"
  end
end