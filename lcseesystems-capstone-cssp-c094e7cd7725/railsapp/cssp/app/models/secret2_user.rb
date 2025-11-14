class Secret2User < ApplicationRecord
  belongs_to :secret
  belongs_to :user
end
