class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  def self.from_omniauth(auth)
    # 1️⃣ Find user by email first
    user = User.find_by(email: auth.info.email)

    if user
      # 2️⃣ Link Google account if not linked yet
      user.update!(
        provider: auth.provider,
        uid: auth.uid,
        name: auth.info.name.presence || user.name,
        avatar_url: auth.info.image.presence || user.avatar_url
      )
      return user
    end

    # 3️⃣ Create new user if email does not exist
    User.create!(
      email: auth.info.email,
      password: Devise.friendly_token[0, 20],
      name: auth.info.name,
      avatar_url: auth.info.image,
      provider: auth.provider,
      uid: auth.uid
    )
  end
end
