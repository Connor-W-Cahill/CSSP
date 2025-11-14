class User2Group < ApplicationRecord
  belongs_to :user
  belongs_to :group

  def gname
    return Group.where(:id => self.group_id).first.name
  end
  
end
