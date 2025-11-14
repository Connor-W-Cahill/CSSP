# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)
Group.create(name: "Admin", description: "Default immutable admin group")

if Rails.env.development?
  puts "DEV MODE"
  user = User.create(email: ENV["CSSP_ADMIN_EMAIL"], password: ENV['CSSP_ADMIN_PASSWORD'], password_confirmation: ENV['CSSP_ADMIN_PASSWORD'])
  User2Group.create(user_id: user.id, group_id: 1)
end

if Rails.env.test?
  puts "TEST MODE"
  user = User.create(email: ENV["CSSP_ADMIN_EMAIL"], password: ENV['CSSP_ADMIN_PASSWORD'], password_confirmation: ENV['CSSP_ADMIN_PASSWORD'])
  User2Group.create(user_id: user.id, group_id: 1)
end
