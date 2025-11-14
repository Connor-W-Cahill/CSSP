class User < ApplicationRecord
  has_many :secret2users
  has_many :secrets, through: :secret2users
  #  has_many :user2instances
  #  has_many :instances, through: :user2instances

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  if Rails.env.production?
    devise :database_authenticatable, :rememberable,
           :validatable, :trackable, :omniauthable,
           omniauth_providers: [:google_oauth2]
  else
    devise :database_authenticatable, :registerable,
           :rememberable, :validatable, :trackable,
           :omniauthable, omniauth_providers: [:google_oauth2]
  end

  def self.from_omniauth(auth)
    #If account already exists in record, update record with Oauth2 info (pre-populated)
    if User.find_by(email: auth.info.email) != nil
      account = User.find_by(email: auth.info.email)
      account.password = Devise.friendly_token[0, 20]
      account.provider = auth.provider
      account.uid = auth.uid
      account.save
      account #Logging?
    end
    #If Oauth2 account doesn't exist in record, create it (not pre-populated)
    user = where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
    end
    #If user is the default admin, ensure they are the admin
    if user.email.eql? ENV["CSSP_ADMIN_EMAIL"]
      assoc = User2Group.where(user_id: user.id, group_id: 1).first
      unless assoc
        assoc = User2Group.create(user_id: user.id, group_id: 1)
      end
    end
    user #Logging?
  end
end
