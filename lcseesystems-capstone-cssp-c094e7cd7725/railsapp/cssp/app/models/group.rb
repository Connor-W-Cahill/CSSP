class Group < ApplicationRecord

    has_many :user2groups
    has_many :secret2groups
    has_many :users, through: :user2groups
  
    def id_with_name
      return "#{self.id} | #{self.name}"
    end

end
