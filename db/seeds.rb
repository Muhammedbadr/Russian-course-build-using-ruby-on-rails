require "faker"

puts "🌱 Seeding database..."

Post.destroy_all
Category.destroy_all

puts "📚 Seeding posts..."

4.times do
  Post.create!(
    title: "🇷🇺 10,000 WORDS IN FREQUENCY ORDER #7",
    video_url: "https://www.youtube.com/live/xCKkc8SrsV0",
    created_at: Faker::Time.backward(days: 7),
    updated_at: Time.current,
    pro: true
  )
end

puts "🏷️ Seeding categories..."

[
  "Grammar",
  "Phrasal Verbs",
  "Words"
].each do |name|
  Category.find_or_create_by!(name: name)
end

admin_email = Rails.application.credentials.dig(:admin, :email)
admin_password = Rails.application.credentials.dig(:admin, :password)

if admin_email.present? && admin_password.present?
  admin = User.find_or_initialize_by(email: admin_email)

  admin.update!(
    password: admin_password,
    password_confirmation: admin_password,
    admin: true
  )

  puts "✅ Admin user ready: #{admin_email}"
else
  puts "⚠️ Admin credentials not found in credentials"
end

puts "✅ Seeding finished!"
