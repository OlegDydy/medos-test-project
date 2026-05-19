class JwtDenylist < ApplicationRecord
  # TODO: Возможно Allowlist будет лучше так как позволяет отслеживать активные сессии
  include Devise::JWT::RevocationStrategies::Denylist

  self.table_name = "jwt_denylist"
end
