class Admin < ApplicationRecord
  devise :database_authenticatable, :jwt_authenticatable, :lockable, :trackable, :validatable,
    jwt_revocation_strategy: JwtDenylist
end
