require 'kafka'
require 'json'
require 'redis'

redis = Redis.new(host: "redis", port: 6379)
kafka = Kafka.new(["kafka:29092"], client_id: "adsb-map-consumer")

consumer = kafka.consumer(group_id: "tar1090-redis-bridge")
consumer.subscribe("flight-data", start_from_beginning: false)

begin
  consumer.each_message do |message|
    data = JSON.parse(message.value)
    hex = data["hex"]
    next if hex.nil? || data["lat"].nil? || data["lon"].nil?

    # Standardize field names for tar1090 compliance
    payload = {
      hex: hex,
      flight: (data["flight"] || "UNK").strip,
      alt_baro: data["alt_baro"] || data["alt_geom"] || 0,
      lat: data["lat"],
      lon: data["lon"],
      track: data["track"] || 0,
      gs: data["gs"] || 0, # Ground speed
      last_seen: Time.now.to_i # Internal tracker for cleanup
    }

    redis.set("aircraft:#{hex}", payload.to_json, ex: 60)
  end
rescue Interrupt
  puts "Stopping consumer.."
ensure
  consumer.stop
end
