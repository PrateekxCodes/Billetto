require 'net/http'
require 'uri'
require 'json'

id = "BLT2KP873HW35W89Q1XVWDQ1R"
secret = "Y0nWbVYyIED2DPzvxA0.Mv2AghUIdhiXV1Wqx7k6k<VQgYWsWJ"

url = "https://billetto.dk/api/v3/organiser/events"

headers_to_test = [
  { "X-API-KEY" => id, "X-API-SECRET" => secret },
  { "X-Billetto-Access-Key-Id" => id, "X-Billetto-Secret-Access-Key" => secret },
  { "X-Access-Key-Id" => id, "X-Access-Key-Secret" => secret },
  { "Api-Key-Id" => id, "Api-Key-Secret" => secret },
  { "X-API-Id" => id, "X-API-Secret" => secret },
  { "X-Billetto-Api-Key" => id, "X-Billetto-Api-Secret" => secret },
  { "Authorization" => "Basic " + ["#{id}:#{secret}"].pack('m0') },
  { "access-key-id" => id, "access-key-secret" => secret },
  { "X-Billetto-Access-Key-ID" => id, "X-Billetto-Secret-Access-Key" => secret }
]

urls_to_test = [
  "https://billetto.dk/api/v3/organiser/events",
  "https://api.billetto.com/v3/organiser/events"
]

urls_to_test.each do |url|
  puts "\nTesting Endpoint: #{url}"
  headers_to_test.each do |headers|
    uri = URI.parse(url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    request = Net::HTTP::Get.new(uri.request_uri)
    headers.each { |k, v| request[k] = v }
    
    response = http.request(request)
    puts "  Headers: #{headers.keys.join(', ')} -> Status: #{response.code}"
    if response.code == "200"
      puts "    SUCCESS!"
      puts response.body[0..500]
      exit
    end
  end

  puts "  Testing Query Params for #{url}"
  uri = URI.parse(url)
  uri.query = URI.encode_www_form({ access_key_id: id, access_key_secret: secret })
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = true
  request = Net::HTTP::Get.new(uri.request_uri)
  response = http.request(request)
  puts "    Status: #{response.code}"
  if response.code == "200"
    puts "    SUCCESS!"
    exit
  end
end
