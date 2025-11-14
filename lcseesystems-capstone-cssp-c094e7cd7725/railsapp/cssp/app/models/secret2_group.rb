class Secret2Group < ApplicationRecord
  belongs_to :secret
  belongs_to :group
end
