# Idempotent seeds: a few users, a handful of categories, and ~50 listings.

categories = ["Furniture", "Electronics", "Clothing", "Books", "Vehicles", "Sports", "Home & Garden"]
  .map { |name| Category.find_or_create_by!(name: name) }

users = [
  ["alice@example.com", "Alice Adams"],
  ["bob@example.com", "Bob Brown"],
  ["carol@example.com", "Carol Chen"],
  ["dave@example.com", "Dave Diaz"]
].map do |email, name|
  User.find_or_create_by!(email: email) do |u|
    u.password = "password"
    u.name = name
  end
end

titles_by_category = {
  "Furniture" => ["Mid-century chair", "Oak dining table", "IKEA bookshelf", "Standing desk", "Reading lamp"],
  "Electronics" => ["MacBook Air M2", "Sony WH-1000XM5", "iPad Pro 11", "Nintendo Switch OLED", "Kindle Paperwhite"],
  "Clothing" => ["Patagonia down jacket", "Levi's 501 jeans", "Wool overcoat", "Running shoes (size 10)", "Cashmere scarf"],
  "Books" => ["Sapiens by Harari", "Designing Data-Intensive Applications", "The Pragmatic Programmer", "Atomic Habits", "Refactoring (Fowler)"],
  "Vehicles" => ["2018 Honda Civic", "Trek mountain bike", "Vespa scooter (low mileage)", "Electric kick scooter", "Roof rack with cross bars"],
  "Sports" => ["Yoga mat (lightly used)", "Peloton bike", "Tennis racket — Wilson Pro", "Climbing harness + helmet", "Camping tent (4-person)"],
  "Home & Garden" => ["Cordless drill set", "Ceramic planter set", "Outdoor patio set", "Kitchen knife block", "Robot vacuum"]
}

prices_by_category = {
  "Furniture" => 25..600,
  "Electronics" => 80..1800,
  "Clothing" => 15..400,
  "Books" => 5..40,
  "Vehicles" => 200..18000,
  "Sports" => 20..1500,
  "Home & Garden" => 10..800
}

categories.each do |category|
  titles_by_category.fetch(category.name).each_with_index do |title, idx|
    next if Listing.exists?(title: title, category: category)

    Listing.create!(
      title: title,
      description: "Selling: #{title}. Good condition. Pickup or local delivery. Item #{idx + 1} in #{category.name}.",
      price: rand(prices_by_category.fetch(category.name)),
      category: category,
      user: users.sample,
      status: ["active", "active", "active", "draft", "sold"].sample
    )
  end
end

puts "Seeds complete: #{User.count} users, #{Category.count} categories, #{Listing.count} listings."
