class CardPolicy < ApplicationPolicy
  def show?
    record.list.board.user_id == user.id
  end

  def create?
    record.list.board.user_id == user.id
  end

  def update?
    record.list.board.user_id == user.id
  end

  def destroy?
    record.list.board.user_id == user.id
  end

  class Scope < Scope
    def resolve
      scope.joins(list: :board).where(boards: { user_id: user.id })
    end
  end
end


