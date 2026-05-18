require 'redis'
require 'json'
require 'fileutils'

OUTPUT_DIR = '/app/aircraft_data/data'
OUTPUT_FILE = File.join(OUTPUT_DIR, "aircraft.json")
FileUtils.mkdir_p(OUTPUT_DIR)
redis = Redis.new(host: "redis", port: 6379)

loop do
  begin
    now = Time.now.to_i

    keys = redis.keys("aircraft:*")

    aircraft_list = []
    unless keys.empty?
      raw_aircraft = redis.mget(*keys)
      aircraft_list = raw_aircraft.compact.map { |raw| JSON.parse(raw) }
    end

    payload = {
      now:,
      messages: aircraft_list.empty? ? 0 : 100,
      aircraft: aircraft_list
    }

    temp_file = "#{OUTPUT_FILE}.tmp"
    File.write(temp_file, payload.to_json)
    File.rename(temp_file, OUTPUT_FILE)
  rescue => e
      puts "error compiling file: #{e.message}"
  end

  sleep 1
end
