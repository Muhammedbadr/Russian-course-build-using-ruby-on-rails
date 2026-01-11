class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable,
         :omniauthable, omniauth_providers: [:google_oauth2]

 def self.from_omniauth(auth)
  user = where(provider: auth.provider, uid: auth.uid).first
  user ||= find_by(email: auth.info.email)

  if user
    user.update!(
      provider: auth.provider,
      uid: auth.uid,
      name: auth.info.name,
      avatar_url: auth.info.image.presence || user.avatar_url
    )
    return user
  end

  create!(
    email: auth.info.email,
    password: Devise.friendly_token[0, 20],
    name: auth.info.name,
    avatar_url: auth.info.image,
    provider: auth.provider,
    uid: auth.uid
  )
end

end
