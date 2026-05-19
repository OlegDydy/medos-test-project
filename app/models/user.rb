class User < ApplicationRecord
  devise :database_authenticatable, :jwt_authenticatable, :recoverable, :trackable, :validatable,
    jwt_revocation_strategy: JwtDenylist
end
