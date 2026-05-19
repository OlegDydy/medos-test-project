class Admin < ApplicationRecord
  devise :database_authenticatable, :jwt_authenticatable, :lockable, :trackable, :timeoutable, :validatable,
    jwt_revocation_strategy: JwtDenylist
end
