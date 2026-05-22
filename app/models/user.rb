class User < ApplicationRecord
  devise :database_authenticatable, :jwt_authenticatable, :recoverable, :trackable, :validatable,
    jwt_revocation_strategy: JwtDenylist

  has_many :tasks
  has_many :master_tasks
end
