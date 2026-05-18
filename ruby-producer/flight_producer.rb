require 'httparty'
require 'kafka'
require 'json'

kafka = Kafka.new(["kafka:29092"], client_id: "adsb-ruby-producer")
producer = kafka.async_producer

TOPIC  = "flight-data"
API_URL = "https://api.adsb.lol/v2/lat/-23.5328/lon/-46.7920/dist/250"

puts "Starting ADS-B Ruby Producer. Press Ctrl-C to stop."

begin
  loop do
    puts "Fetching live flight data..."
    response = HTTParty.get(API_URL)

    if response.code == 200
      data = JSON.parse(response.body)
      aircraft_list = data["ac"] || []

      puts "Found #{aircraft_list.length} aircraft. Sending to Kafka..."

      aircraft_list.each do |aircraft|
        payload = aircraft.to_json

        producer.produce(payload, topic: TOPIC)
      end

      producer.deliver_messages
    else
      puts "Failed to fetch data: HTTP #{response.code}"
    end

    sleep 10
  end
rescue Interrupt
  puts "\nStopping producer safely..."
ensure
  producer.shutdown
  puts "Shutdown complete."
end
