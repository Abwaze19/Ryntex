class ListPolicy < ApplicationPolicy
  def show?
    record.board.user_id == user.id
  end

  def create?
    record.board.user_id == user.id
  end

  def update?
    record.board.user_id == user.id
  end

  def destroy?
    record.board.user_id == user.id
  end

  class Scope < Scope
    def resolve
      scope.joins(:board).where(boards: { user_id: user.id })
    end
  end
end


