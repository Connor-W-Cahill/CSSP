class Secret < ApplicationRecord
  has_many :secret2users
  has_many :users, through: :secret2users

  has_many :secret2groups
  has_many :groups, through: :secret2groups

#    has_many :ami2secrets
  
  def list_id_with_name
    return "#{self.id} | #{self.secret_name}"
  end
    
end
