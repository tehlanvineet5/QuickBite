require "io/console"

namespace :admin do
  desc "Create a confirmed restaurant admin"

  task new: :environment do
    print "Enter admin name: "
    name = STDIN.gets&.strip

    print "Enter admin email: "
    email = STDIN.gets&.strip

    print "Enter password: "
    password = STDIN.noecho(&:gets)&.chomp
    puts

    print "Confirm password: "
    password_confirmation = STDIN.noecho(&:gets)&.chomp
    puts

    admin = User.new(
      name: name,
      email: email,
      password: password,
      password_confirmation: password_confirmation,
      role: :admin
    )

    admin.skip_confirmation!
    admin.save!

    puts "Admin created successfully."
  end
end
